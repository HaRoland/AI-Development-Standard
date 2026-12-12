"""命令行接口测试（VER-HEAT-006 / FR-HEAT-003）。"""

from __future__ import annotations

import contextlib
import io
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from heat1d.cli import EXIT_INVALID, EXIT_OK, main  # noqa: E402


class TestCli(unittest.TestCase):
    def _run(self, argv):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = main(argv)
        return code, out.getvalue(), err.getvalue()

    def test_default_run_prints_summary(self) -> None:
        code, out, _ = self._run([])
        self.assertEqual(code, EXIT_OK)
        for key in ("nx=", "dt=", "nsteps=", "u_max=", "l2_error="):
            self.assertIn(key, out)

    def test_invalid_parameter_exit_code(self) -> None:
        code, out, err = self._run(["--nx", "2"])
        self.assertEqual(code, EXIT_INVALID)
        self.assertEqual(out, "")
        self.assertIn("参数错误", err)

    def test_safety_one_is_accepted_at_limit(self) -> None:
        """safety=1.0 时 r 恰为 0.5，仍属稳定范围（边界用例）。"""
        code, out, _ = self._run(["--safety", "1.0"])
        self.assertEqual(code, EXIT_OK)
        self.assertIn("ratio=0.500000", out)

    def test_version_flag(self) -> None:
        with self.assertRaises(SystemExit) as ctx:
            self._run(["--version"])
        self.assertEqual(ctx.exception.code, 0)


if __name__ == "__main__":  # pragma: no cover
    unittest.main(verbosity=2)


class TestCsvExport(unittest.TestCase):
    """VER-HEAT-008 / FR-HEAT-005：CSV 导出的格式与内容。"""

    def _run(self, argv):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = main(argv)
        return code, out.getvalue(), err.getvalue()

    def test_csv_has_header_and_all_nodes(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "out.csv"
            code, _, _ = self._run(["--nx", "11", "--csv", str(path)])
            self.assertEqual(code, EXIT_OK)
            lines = path.read_text(encoding="utf-8").splitlines()
            self.assertEqual(lines[0], "x,u")
            self.assertEqual(len(lines), 12)  # 表头 + 11 个节点

    def test_csv_boundaries_are_zero(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "out.csv"
            self._run(["--nx", "11", "--csv", str(path)])
            rows = path.read_text(encoding="utf-8").splitlines()[1:]
            first = [float(v) for v in rows[0].split(",")]
            last = [float(v) for v in rows[-1].split(",")]
            self.assertEqual(first[1], 0.0)
            self.assertEqual(last[1], 0.0)

    def test_csv_x_is_monotonic(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "out.csv"
            self._run(["--nx", "21", "--length", "2.0", "--csv", str(path)])
            xs = [float(line.split(",")[0]) for line in path.read_text(encoding="utf-8").splitlines()[1:]]
            self.assertEqual(xs[0], 0.0)
            self.assertAlmostEqual(xs[-1], 2.0, places=10)
            self.assertEqual(xs, sorted(xs))

    def test_csv_write_failure_returns_io_exit_code(self) -> None:
        missing_dir = pathlib.Path("no_such_dir_for_heat1d") / "out.csv"
        code, _, err = self._run(["--csv", str(missing_dir)])
        self.assertEqual(code, 4)
        self.assertIn("写入失败", err)
