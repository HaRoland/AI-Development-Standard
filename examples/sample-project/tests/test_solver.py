"""Heat1D 求解核心的单元测试。

用例与 VER 的对应关系见
changes/archive/2026-12-12-heat1d-solver/verification.md 第 2 节。
"""

from __future__ import annotations

import math
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from heat1d import (  # noqa: E402
    InvalidParameterError,
    UnstableSchemeError,
    analytic_solution,
    l2_error,
    max_stable_dt,
    solve,
    stability_ratio,
)


class TestDecayAgainstAnalytic(unittest.TestCase):
    """VER-HEAT-001 / NFR-HEAT-001：正弦模态衰减与解析解一致。"""

    def test_sine_mode_decay_matches_analytic(self) -> None:
        length, alpha, t_end = 1.0, 1e-3, 0.05
        result = solve(nx=101, length=length, alpha=alpha, t_end=t_end)
        exact = [
            analytic_solution(x, t_end, alpha, length) for x in result.x
        ]
        dx = length / (101 - 1)
        error = l2_error(result.u, exact, dx)
        self.assertLessEqual(
            error,
            1e-3,
            msg=f"L2 误差 {error:.3e} 超过设计容差 1e-3（AC-HEAT-004）",
        )

    def test_center_value_matches_analytic_at_center(self) -> None:
        length, alpha, t_end = 1.0, 1e-3, 0.05
        result = solve(nx=101, length=length, alpha=alpha, t_end=t_end)
        center = len(result.u) // 2
        expected = analytic_solution(result.x[center], t_end, alpha, length)
        self.assertAlmostEqual(result.u[center], expected, delta=1e-3)


class TestStabilityGuard(unittest.TestCase):
    """VER-HEAT-002 / EDGE-HEAT-002：超出稳定极限必须拒绝。"""

    def test_ratio_above_limit_raises(self) -> None:
        dx = 0.01
        dt = 0.6 * dx * dx / 1e-3  # r = 0.6 > 0.5
        with self.assertRaises(UnstableSchemeError):
            solve(nx=101, dt=dt, t_end=1.0)

    def test_max_stable_dt_gives_ratio_half(self) -> None:
        dx = 0.01
        dt = max_stable_dt(1e-3, dx)
        self.assertAlmostEqual(stability_ratio(1e-3, dt, dx), 0.5, places=12)

    def test_auto_step_is_stable(self) -> None:
        result = solve(nx=51, t_end=0.05, safety=0.9)
        self.assertLessEqual(result.ratio, 0.5)
        self.assertGreater(result.ratio, 0.0)


class TestBoundaryAndInitialConditions(unittest.TestCase):
    """VER-HEAT-003 / FR-HEAT-001：Dirichlet 边界与初值。"""

    def test_boundaries_are_zero(self) -> None:
        result = solve(nx=41, t_end=0.01)
        self.assertEqual(result.u[0], 0.0)
        self.assertEqual(result.u[-1], 0.0)
        self.assertEqual(result.x[0], 0.0)

    def test_uniform_initial_profile_relaxes_to_zero(self) -> None:
        nx = 21
        initial = [1.0] * nx
        result = solve(nx=nx, t_end=300.0, initial=initial)
        self.assertEqual(result.u[0], 0.0)
        self.assertEqual(result.u[-1], 0.0)
        self.assertLess(max(result.u), 0.5, msg="常值初值应向内衰减")


class TestParameterValidation(unittest.TestCase):
    """VER-HEAT-004 / EDGE-HEAT-001：非法参数必须明确拒绝。"""

    def test_nx_too_small(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(nx=2)

    def test_non_positive_alpha(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(alpha=0.0)

    def test_non_positive_t_end(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(t_end=0.0)

    def test_initial_length_mismatch(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(nx=10, initial=[0.0] * 5)

    def test_dt_greater_than_t_end_rejected(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(nx=10, dt=1.0, t_end=0.5)

    def test_invalid_safety(self) -> None:
        with self.assertRaises(InvalidParameterError):
            solve(nx=10, safety=1.5)


class TestNumerics(unittest.TestCase):
    """VER-HEAT-005 / FR-HEAT-001：数值工具的确定性行为。"""

    def test_l2_error_zero_for_identical_series(self) -> None:
        series = [0.0, 1.0, 0.0]
        self.assertEqual(l2_error(series, series, 0.5), 0.0)

    def test_l2_error_known_value(self) -> None:
        result = l2_error([0.0, 1.0], [0.0, 0.0], 0.5)
        self.assertAlmostEqual(result, math.sqrt(0.5), places=12)

    def test_solution_is_reproducible(self) -> None:
        first = solve(nx=31, t_end=0.01)
        second = solve(nx=31, t_end=0.01)
        self.assertEqual(first.u, second.u)
        self.assertEqual(first.dt, second.dt)

    def test_non_finite_initial_is_reported(self) -> None:
        """VER-HEAT-005 / EDGE-HEAT-003：出现非有限值时终止并报告发散。"""
        nx = 11
        initial = [0.0] * nx
        initial[5] = float("nan")
        with self.assertRaises(UnstableSchemeError):
            solve(nx=nx, t_end=0.01, initial=initial)


if __name__ == "__main__":  # pragma: no cover
    unittest.main(verbosity=2)
