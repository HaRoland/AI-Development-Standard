"""Heat1D 命令行接口（FR-HEAT-003）。

机器可读结果走 stdout；诊断信息走 stderr；退出码区分成功与失败。
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import List, Optional

from . import __version__
from .solver import (
    InvalidParameterError,
    UnstableSchemeError,
    analytic_solution,
    l2_error,
    solve,
)

EXIT_OK = 0
EXIT_INVALID = 2
EXIT_UNSTABLE = 3
EXIT_IO = 4


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="heat1d",
        description="一维瞬态热传导显式差分求解器（FTCS）",
    )
    parser.add_argument("--nx", type=int, default=101, help="节点数，默认 101")
    parser.add_argument("--length", type=float, default=1.0, help="区域长度，默认 1.0")
    parser.add_argument("--alpha", type=float, default=1e-3, help="热扩散系数，默认 1e-3")
    parser.add_argument("--t-end", type=float, default=0.05, help="终止时间，默认 0.05")
    parser.add_argument("--safety", type=float, default=0.9, help="步长安全系数，默认 0.9")
    parser.add_argument("--csv", metavar="PATH", default=None, help="导出节点数据到 CSV 文件")
    parser.add_argument("--version", action="version", version=f"heat1d {__version__}")
    return parser


def main(argv: Optional[List[str]] = None) -> int:
    args = build_parser().parse_args(argv)
    try:
        result = solve(
            nx=args.nx,
            length=args.length,
            alpha=args.alpha,
            t_end=args.t_end,
            safety=args.safety,
        )
    except InvalidParameterError as exc:
        print(f"参数错误: {exc}", file=sys.stderr)
        return EXIT_INVALID
    except UnstableSchemeError as exc:
        print(f"不稳定: {exc}", file=sys.stderr)
        return EXIT_UNSTABLE

    dx = args.length / (args.nx - 1)
    exact = [analytic_solution(x, args.t_end, args.alpha, args.length) for x in result.x]
    error = l2_error(result.u, exact, dx)

    print(f"nx={args.nx} length={args.length} alpha={args.alpha} t_end={args.t_end}")
    print(f"dt={result.dt:.6e} nsteps={result.nsteps} ratio={result.ratio:.6f}")
    print(f"u_max={max(result.u):.10f}")
    print(f"l2_error={error:.6e}")

    if args.csv is not None:
        try:
            write_csv(Path(args.csv), result)
        except OSError as exc:
            print(f"写入失败: {exc}", file=sys.stderr)
            return EXIT_IO
    return EXIT_OK


def write_csv(path: Path, result) -> None:
    """把节点数据写为 CSV：首行 `x,u`，随后每行 `x,u`（8 位有效数字科学计数）。

    已存在的同名文件会被覆盖（路径由用户显式指定）。
    """
    lines = ["x,u"]
    lines.extend(f"{x:.8e},{u:.8e}" for x, u in zip(result.x, result.u))
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
