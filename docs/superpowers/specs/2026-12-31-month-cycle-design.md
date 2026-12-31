# Month cycle settings

## Goal

Let each person choose the day their monthly budget starts. A start day of 5 means 5 Jan through 4 Feb, then 5 Feb through 4 Mar. Settings is the place to change that day.

## Decisions

- The cycle is global, stored in preferences with the other settings.
- Allowed start days are 1 through 28, so every month has that date.
- Default is 1, which keeps the current calendar month.
- A cycle that starts on day D runs from D of one month through day D-1 of the next month. Day D belongs to the cycle that starts that day.
- Daily, weekly, and yearly periods stay calendar-based.
- Changing the start day does not recut the current monthly period's start date. If the new cycle would leave a gap after the current period ends, the current period is extended through the day before the next new cycle start.

## Period math

`budgetPeriodRange('monthly', date, monthStartDay: D)`:

- If `date.day >= D`, start is D of that month.
- If `date.day < D`, start is D of the previous month.
- End is the day before the next start: `DateTime(start.year, start.month + 1, D - 1)`.

Examples with D = 5:

- 10 Jan 2026 → 5 Jan 2026 to 4 Feb 2026
- 3 Jan 2026 → 5 Dec 2025 to 4 Jan 2026
- 5 Jan 2026 → 5 Jan 2026 to 4 Feb 2026
- 4 Feb 2026 → 5 Jan 2026 to 4 Feb 2026

With D = 1, 10 Jan 2026 stays 1 Jan 2026 to 31 Jan 2026.

## Changing the cycle

When the start day changes:

1. Save the new day.
2. For each active monthly period on today, keep its start date.
3. Let `nextStart` be the first new cycle start strictly after the current end date.
4. If `nextStart - 1 day` is after the current end date, set the end date to that day.

Examples:

- Current period 1 Jan–31 Jan, start day changes to 5 → extend to 4 Feb. Next cycle is 5 Feb–4 Mar.
- Current period 5 Jan–4 Feb, start day changes to 1 → extend to 28 Feb. Next cycle is 1 Mar–31 Mar.

Saving a budget while a current monthly period is already active updates that active period. It does not create a second overlapping period for the new cycle dates.

## Settings

Settings gets a Planning section with a Month cycle row. The row shows the start day and the matching range, for example `5th · 5th to 4th`. Tapping it opens a picker of days 1–28.

## Budget month browser

The budget screen steps by cycle, not by calendar month. The header shows the cycle range. Loading uses a date inside that cycle, and the current cycle uses today so weekly budgets stay visible.

## Unchanged

- Home Daily Funds already divides remaining by the active period length, so it follows the cycle once periods use the new dates.
- Budget spending still uses each period's stored start and end dates.
- Today's Spend is unchanged.
