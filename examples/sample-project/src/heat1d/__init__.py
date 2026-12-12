"""Heat1D：一维瞬态热传导显式差分求解器（示例项目）。

对应能力：HEAT
对应需求：FR-HEAT-001（求解）、FR-HEAT-002（稳定性保护）
"""

from __future__ import annotations

__version__ = "0.2.0"

from .solver import (  # noqa: E402,F401
    InvalidParameterError,
    Solution,
    UnstableSchemeError,
    analytic_solution,
    l2_error,
    max_stable_dt,
    solve,
    stability_ratio,
)

__all__ = [
    "InvalidParameterError",
    "Solution",
    "UnstableSchemeError",
    "analytic_solution",
    "l2_error",
    "max_stable_dt",
    "solve",
    "stability_ratio",
]
