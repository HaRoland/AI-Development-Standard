"""一维瞬态热传导求解核心（纯计算，无 IO）。

控制方程 : u_t = alpha * u_xx,  x in [0, L]
边界条件 : u(0, t) = u(L, t) = 0        （Dirichlet）
初始条件 : u(x, 0) = sin(pi * x / L)    （默认）
离散格式 : FTCS（前向时间 / 中心空间）
稳定性   : r = alpha * dt / dx^2 <= 0.5

设计依据见 changes/archive/2026-12-12-heat1d-solver/design.md 第 6、12 章。
"""

from __future__ import annotations

import math
from dataclasses import dataclass
from typing import Iterable, Sequence

STABILITY_LIMIT = 0.5
"""FTCS 格式的稳定性上限（r <= 0.5）。来源：von Neumann 分析，见设计文档 12.5。"""


class InvalidParameterError(ValueError):
    """参数越界或类型不合法（对应 EDGE-HEAT-001）。"""


class UnstableSchemeError(RuntimeError):
    """时间步长超出稳定极限或计算发散（对应 EDGE-HEAT-002）。"""


@dataclass(frozen=True)
class Solution:
    """一次求解的结果。

    Attributes:
        x:     节点坐标（长度 nx，单位与 length 相同）。
        u:     节点温度（长度 nx）。
        dt:    实际使用的时间步长。
        nsteps: 实际执行的步数。
        ratio: 实际稳定性比值 r = alpha*dt/dx^2。
    """

    x: tuple
    u: tuple
    dt: float
    nsteps: int
    ratio: float
    t_final: float


def stability_ratio(alpha: float, dt: float, dx: float) -> float:
    """返回稳定性比值 r = alpha*dt/dx^2。"""
    if dx <= 0.0:
        raise InvalidParameterError("dx 必须为正数")
    return alpha * dt / (dx * dx)


def max_stable_dt(alpha: float, dx: float, safety: float = 1.0) -> float:
    """返回满足 r <= 0.5 的最大时间步长（可乘安全系数）。

    Args:
        alpha:  热扩散系数，> 0。
        dx:     空间步长，> 0。
        safety: 安全系数，0 < safety <= 1。
    """
    if alpha <= 0.0:
        raise InvalidParameterError("alpha 必须为正数")
    if dx <= 0.0:
        raise InvalidParameterError("dx 必须为正数")
    if not (0.0 < safety <= 1.0):
        raise InvalidParameterError("safety 必须在 (0, 1] 内")
    return safety * STABILITY_LIMIT * dx * dx / alpha


def analytic_solution(x: float, t: float, alpha: float, length: float) -> float:
    """正弦初值问题的解析解：exp(-alpha*(pi/L)^2*t) * sin(pi*x/L)。"""
    k = math.pi / length
    return math.exp(-alpha * k * k * t) * math.sin(k * x)


def l2_error(u_num: Sequence[float], u_ref: Sequence[float], dx: float) -> float:
    """离散 L2 范数误差：sqrt(sum((u_num-u_ref)^2) * dx)。"""
    if len(u_num) != len(u_ref):
        raise InvalidParameterError("两个序列长度必须一致")
    if dx <= 0.0:
        raise InvalidParameterError("dx 必须为正数")
    total = math.fsum((a - b) * (a - b) for a, b in zip(u_num, u_ref))
    return math.sqrt(total * dx)


def solve(
    nx: int = 101,
    length: float = 1.0,
    alpha: float = 1e-3,
    t_end: float = 0.05,
    safety: float = 0.9,
    dt: float | None = None,
    initial: Iterable[float] | None = None,
) -> Solution:
    """求解一维热传导问题。

    Args:
        nx:      节点数（>= 3）。
        length:  区域长度（> 0）。
        alpha:   热扩散系数（> 0）。
        t_end:   终止时间（> 0）。
        safety:  自动选步长时的安全系数，(0, 1]。
        dt:      指定时间步长；None 时按安全系数自动选择。
        initial: 初始温度分布（长度 nx）；None 时使用正弦初值。

    Raises:
        InvalidParameterError: 参数越界。
        UnstableSchemeError:   步长超出稳定极限，或计算出现非有限值。
    """
    if nx < 3:
        raise InvalidParameterError("nx 必须 >= 3（至少一个内部节点）")
    if length <= 0.0:
        raise InvalidParameterError("length 必须为正数")
    if alpha <= 0.0:
        raise InvalidParameterError("alpha 必须为正数")
    if t_end <= 0.0:
        raise InvalidParameterError("t_end 必须为正数")

    dx = length / (nx - 1)
    if dt is None:
        dt = max_stable_dt(alpha, dx, safety)
        nsteps = max(1, int(math.ceil(t_end / dt)))
        dt = t_end / nsteps
    else:
        if dt <= 0.0:
            raise InvalidParameterError("dt 必须为正数")
        if dt > t_end:
            raise InvalidParameterError("dt 不能大于 t_end")
        nsteps = max(1, int(math.ceil(t_end / dt)))

    ratio = stability_ratio(alpha, dt, dx)
    if ratio > STABILITY_LIMIT + 1e-12:
        raise UnstableSchemeError(
            f"时间步长超出稳定极限: r={ratio:.6f} > 0.5 (dt={dt:.3e}, dx={dx:.3e})"
        )

    if initial is None:
        u = [math.sin(math.pi * (i * dx) / length) for i in range(nx)]
    else:
        u = [float(v) for v in initial]
        if len(u) != nx:
            raise InvalidParameterError(f"initial 长度应为 {nx}，实际 {len(u)}")

    u[0] = 0.0
    u[-1] = 0.0

    for _ in range(nsteps):
        previous = u
        u = previous[:]
        for i in range(1, nx - 1):
            u[i] = previous[i] + ratio * (
                previous[i + 1] - 2.0 * previous[i] + previous[i - 1]
            )
        u[0] = 0.0
        u[-1] = 0.0

    if not all(math.isfinite(v) for v in u):
        raise UnstableSchemeError("计算结果出现非有限值（发散）")

    x = tuple(i * dx for i in range(nx))
    return Solution(x=x, u=tuple(u), dt=dt, nsteps=nsteps, ratio=ratio, t_final=nsteps * dt)
