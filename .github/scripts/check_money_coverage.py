#!/usr/bin/env python3
"""Fail when money and budget line coverage is below 90%."""

from __future__ import annotations

import re
import sys
from pathlib import Path

# Same glob as the K-06 coverage gate.
PATTERN = re.compile(
    r"(core/money/money\.dart|features/(transaction|budget|category)/(domain|data)/|get_budget_summary)"
)
THRESHOLD = 90.0


def coverage(path: Path) -> tuple[int, int]:
    hit = total = 0
    current = ""
    for line in path.read_text().splitlines():
        if line.startswith("SF:"):
            current = line[3:].replace("\\", "/")
        elif line.startswith("DA:") and PATTERN.search(current):
            total += 1
            count = line.split(":", 1)[1].split(",", 1)[1]
            if int(float(count)) > 0:
                hit += 1
    return hit, total


def percent(hit: int, total: int) -> float:
    return 100.0 * hit / total if total else 0.0


def main(argv: list[str]) -> int:
    path = Path(next((arg for arg in argv[1:] if not arg.startswith("-")), "coverage/lcov.info"))
    hit, total = coverage(path)
    pct = percent(hit, total)
    print(f"{pct:.1f}%")
    if total == 0 or pct < THRESHOLD:
        print(
            f"money and budget coverage {pct:.1f}% is below {THRESHOLD:.0f}%",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
