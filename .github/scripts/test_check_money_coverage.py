import tempfile
import unittest
from pathlib import Path

import check_money_coverage as coverage


def write_lcov(path: Path, records: list[tuple[str, list[tuple[int, int]]]]) -> None:
    lines: list[str] = []
    for source, hits in records:
        lines.append(f"SF:{source}")
        for line, count in hits:
            lines.append(f"DA:{line},{count}")
        lines.append("end_of_record")
    path.write_text("\n".join(lines) + "\n")


class CoverageTest(unittest.TestCase):
    def test_counts_only_money_and_budget_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "lcov.info"
            write_lcov(
                path,
                [
                    ("lib/core/money/money.dart", [(1, 1), (2, 0)]),
                    ("lib/features/budget/domain/budget_period.dart", [(1, 1)]),
                    ("lib/features/home/presentation/home_view.dart", [(1, 0)]),
                ],
            )
            self.assertEqual(coverage.coverage(path), (2, 3))

    def test_fails_below_ninety_percent(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "lcov.info"
            write_lcov(
                path,
                [("lib/core/money/money.dart", [(i, 1 if i < 8 else 0) for i in range(10)])],
            )
            self.assertEqual(coverage.main(["check", str(path)]), 1)

    def test_passes_at_ninety_percent(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "lcov.info"
            write_lcov(
                path,
                [("lib/features/budget/data/drift_budget_repository.dart", [(i, 1) for i in range(10)])],
            )
            self.assertEqual(coverage.main(["check", str(path)]), 0)


if __name__ == "__main__":
    unittest.main()
