# Month Cycle Settings Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Settings month-cycle start day so monthly budgets can run from a salary date such as the 5th through the 4th.

**Architecture:** Store `monthStartDay` in preferences. Pass it into monthly `budgetPeriodRange`. New monthly periods use the current start day. Changing the start day extends the active monthly period so there is no gap or overlap. The budget month browser steps by cycle.

**Tech Stack:** Flutter, Dart, Drift, SharedPreferences, `flutter_test` with the in-memory `Fixture`.

## Global Constraints

- Start days are 1 through 28. Default is 1.
- Cycle D runs from day D through day D-1 of the next month. Day D starts the new cycle.
- Daily, weekly, and yearly periods stay calendar-based.
- Changing the start day keeps the current monthly period start date and extends the end date only to close a gap.
- Domain code must not import Flutter or Drift.
- Do not commit unless the user asks.

---

### Task 1: Monthly period math

**Files:**
- Modify: `lib/features/budget/domain/budget_period.dart`
- Test: `test/features/budget/budget_period_test.dart`

**Interfaces:**
- Produces: `BudgetPeriod? budgetPeriodRange(String period, DateTime date, {int monthStartDay = 1})`
- Produces: `int clampMonthStartDay(int day)` returning a value in 1..28
- Produces: `DateTime nextMonthCycleStart(DateTime after, int monthStartDay)` first cycle start strictly after `after`

- [ ] **Step 1: Write the failing tests**

Add to `test/features/budget/budget_period_test.dart`:

```dart
  test('monthly with start day 5 runs from the 5th to the 4th', () {
    expect(budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 5), (
      start: DateTime(2026, 1, 5),
      end: DateTime(2026, 2, 4),
    ));
    expect(budgetPeriodRange('monthly', DateTime(2026, 1, 3), monthStartDay: 5), (
      start: DateTime(2025, 12, 5),
      end: DateTime(2026, 1, 4),
    ));
    expect(budgetPeriodRange('monthly', DateTime(2026, 2, 4), monthStartDay: 5), (
      start: DateTime(2026, 1, 5),
      end: DateTime(2026, 2, 4),
    ));
    expect(budgetPeriodRange('monthly', DateTime(2026, 2, 5), monthStartDay: 5), (
      start: DateTime(2026, 2, 5),
      end: DateTime(2026, 3, 4),
    ));
  });

  test('month start day is clamped to 1 through 28', () {
    expect(clampMonthStartDay(0), 1);
    expect(clampMonthStartDay(31), 28);
    expect(
      budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 31),
      budgetPeriodRange('monthly', DateTime(2026, 1, 10), monthStartDay: 28),
    );
  });

  test('nextMonthCycleStart is the first start day after a date', () {
    expect(nextMonthCycleStart(DateTime(2026, 1, 31), 5), DateTime(2026, 2, 5));
    expect(nextMonthCycleStart(DateTime(2026, 2, 4), 1), DateTime(2026, 3, 1));
    expect(nextMonthCycleStart(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 1));
  });
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/budget/budget_period_test.dart`
Expected: FAIL because `monthStartDay`, `clampMonthStartDay`, and `nextMonthCycleStart` are missing.

- [ ] **Step 3: Implement the period helpers**

In `lib/features/budget/domain/budget_period.dart`:

```dart
int clampMonthStartDay(int day) => day < 1 ? 1 : (day > 28 ? 28 : day);

DateTime nextMonthCycleStart(DateTime after, int monthStartDay) {
  final day = clampMonthStartDay(monthStartDay);
  final candidate = DateTime(after.year, after.month, day);
  if (candidate.isAfter(startOfDay(after))) return candidate;
  return DateTime(after.year, after.month + 1, day);
}

BudgetPeriod? budgetPeriodRange(
  String period,
  DateTime date, {
  int monthStartDay = 1,
}) {
  final day = startOfDay(date);
  switch (period) {
    case 'daily':
      return (start: day, end: day);
    case 'weekly':
      final start = DateTime(day.year, day.month, day.day - (day.weekday - 1));
      return (
        start: start,
        end: DateTime(start.year, start.month, start.day + 6),
      );
    case 'monthly':
      final startDay = clampMonthStartDay(monthStartDay);
      final start =
          day.day >= startDay
              ? DateTime(day.year, day.month, startDay)
              : DateTime(day.year, day.month - 1, startDay);
      return (
        start: start,
        end: DateTime(start.year, start.month + 1, startDay - 1),
      );
    case 'yearly':
      return (start: DateTime(day.year, 1, 1), end: DateTime(day.year, 12, 31));
    default:
      return null;
  }
}
```

Keep the existing calendar-month test; default `monthStartDay` is 1.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/budget/budget_period_test.dart`
Expected: PASS

---

### Task 2: Store the start day in settings

**Files:**
- Modify: `lib/core/enums/pref.dart`
- Modify: `lib/features/profile/domain/settings_repository.dart`
- Modify: `lib/features/profile/data/prefs_settings_repository.dart`
- Test: `test/features/profile/profile_test.dart`

**Interfaces:**
- Produces: `int get monthStartDay` defaulting to 1
- Produces: `Future<void> setMonthStartDay(int day)` storing `clampMonthStartDay(day)`

- [ ] **Step 1: Write the failing test**

```dart
  test('month start day defaults to 1 and clamps to 1 through 28', () async {
    expect(settings.monthStartDay, 1);
    await settings.setMonthStartDay(5);
    expect(settings.monthStartDay, 5);
    await settings.setMonthStartDay(31);
    expect(settings.monthStartDay, 28);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/profile/profile_test.dart --name "month start day"`
Expected: FAIL because `monthStartDay` is missing.

- [ ] **Step 3: Implement storage**

Add `monthStartDay` to `Pref`. On `SettingsRepository`:

```dart
  int get monthStartDay;
  Future<void> setMonthStartDay(int day);
```

On `PrefsSettingsRepository`:

```dart
  @override
  int get monthStartDay {
    final day = _prefs.getInt(Pref.monthStartDay);
    return clampMonthStartDay(day == 0 ? 1 : day);
  }

  @override
  Future<void> setMonthStartDay(int day) =>
      _prefs.setInt(Pref.monthStartDay, clampMonthStartDay(day));
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/profile/profile_test.dart --name "month start day"`
Expected: PASS

---

### Task 3: New monthly periods use the saved start day

**Files:**
- Modify: `lib/features/budget/domain/save_budget_use_case.dart`
- Modify: `lib/features/budget/domain/ensure_budget_periods_use_case.dart`
- Modify: `lib/app/di/app_providers.dart`
- Modify: `test/support/fixture.dart`
- Test: `test/features/budget/budget_test.dart`

**Interfaces:**
- Consumes: `SettingsRepository.monthStartDay`, `budgetPeriodRange(..., monthStartDay:)`
- Produces: `SaveBudgetUseCase` and `EnsureBudgetPeriodsUseCase` take `SettingsRepository settings`
- Save updates the active monthly period for today when one exists, instead of creating a second period for a new exact range

- [ ] **Step 1: Write the failing tests**

```dart
  test('a monthly budget uses the saved cycle start day', () async {
    await f.settings.setMonthStartDay(5);
    await f.saveBudget(
      Budget()
        ..title = 'Home'
        ..planned = rs(1000),
      now: DateTime(2026, 1, 10),
    );
    final details = (await f.activeBudgets(DateTime(2026, 1, 10), now: DateTime(2026, 1, 10))).single;
    expect(details.userBudget.startDate, DateTime(2026, 1, 5));
    expect(details.userBudget.endDate, DateTime(2026, 2, 4));
  });

  test('saving a budget updates the active monthly period', () async {
    await f.saveBudget(Budget()..planned = rs(1000), now: DateTime(2026, 1, 10));
    await f.settings.setMonthStartDay(5);
    await f.saveBudget(Budget()..planned = rs(1200), now: DateTime(2026, 1, 10));
    expect(await f.count(f.db.userBudgets), 1);
    expect((await f.activeBudget()).userBudget.planned, rs(1200));
  });
```

The second test uses `activeBudget()`, which reads `midMonth`. Keep that helper, or query `getActive` for 10 Jan.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/budget/budget_test.dart --name "cycle start day"`
Expected: FAIL because periods still use the calendar month.

- [ ] **Step 3: Thread settings into period creation**

`SaveBudgetUseCase` and `EnsureBudgetPeriodsUseCase` take `required SettingsRepository settings`.

Save:

```dart
        final nowAt = now ?? DateTime.now();
        final range = budgetPeriodRange(
          budget.period,
          nowAt,
          monthStartDay: _settings.monthStartDay,
        );
        if (range == null) return;

        final active = (await _budgets.getActive(nowAt, userId: userId))
            .where((d) => d.budget?.id == templateId)
            .firstOrNull;
        final period =
            active?.userBudget ??
            await _budgets.findPeriodBudget(
              templateId,
              start: range.start,
              end: range.end,
            ) ??
            (UserBudget()
              ..startDate = range.start
              ..endDate = range.end);
        period.planned = budget.planned;
```

Ensure uses `_settings.monthStartDay` in both `budgetPeriodRange` calls.

Fixture constructs `PrefsSettingsRepository(LocalManager.instance)` after `preferencesInit`, and passes it into both use cases. App providers pass `c.read()`.

- [ ] **Step 4: Run budget tests**

Run: `flutter test test/features/budget`
Expected: PASS

---

### Task 4: Changing the cycle extends the current monthly period

**Files:**
- Create: `lib/features/budget/domain/apply_month_cycle_use_case.dart`
- Modify: `lib/features/profile/presentation/settings_viewmodel.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/app/di/app_providers.dart`
- Test: `test/features/budget/budget_test.dart`

**Interfaces:**
- Produces: `ApplyMonthCycleUseCase.call(int day, {DateTime? now})`
- SettingsViewModel `setMonthStartDay` calls that use case

- [ ] **Step 1: Write the failing test**

```dart
  test('changing the cycle extends the current monthly period', () async {
    await f.saveBudget(Budget()..planned = rs(1000), now: DateTime(2026, 1, 10));
    await f.applyMonthCycle(5, now: DateTime(2026, 1, 10));
    final current =
        (await f.activeBudgets(DateTime(2026, 1, 10), now: DateTime(2026, 1, 10)))
            .single
            .userBudget;
    expect(current.startDate, DateTime(2026, 1, 1));
    expect(current.endDate, DateTime(2026, 2, 4));
    expect(f.settings.monthStartDay, 5);

    final next =
        (await f.activeBudgets(DateTime(2026, 2, 5), now: DateTime(2026, 2, 5)))
            .single
            .userBudget;
    expect(next.startDate, DateTime(2026, 2, 5));
    expect(next.endDate, DateTime(2026, 3, 4));
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/budget/budget_test.dart --name "changing the cycle"`
Expected: FAIL because `applyMonthCycle` is missing.

- [ ] **Step 3: Implement the use case**

```dart
class ApplyMonthCycleUseCase {
  ApplyMonthCycleUseCase({
    required SettingsRepository settings,
    required BudgetRepository budgets,
    required SessionRepository session,
    required RunInTransaction runInTransaction,
  }) : _settings = settings,
       _budgets = budgets,
       _session = session,
       _runInTransaction = runInTransaction;

  Future<void> call(int day, {DateTime? now}) => _runInTransaction(() async {
    final startDay = clampMonthStartDay(day);
    await _settings.setMonthStartDay(startDay);
    final today = now ?? DateTime.now();
    for (final details in await _budgets.getActive(today, userId: _session.userId)) {
      if (details.budget?.period != 'monthly') continue;
      final period = details.userBudget;
      final nextStart = nextMonthCycleStart(period.endDate, startDay);
      final newEnd = DateTime(nextStart.year, nextStart.month, nextStart.day - 1);
      if (!newEnd.isAfter(period.endDate)) continue;
      period.endDate = newEnd;
      await _budgets.savePeriodBudget(
        period,
        templateId: details.budget!.id,
        userId: _session.userId,
      );
    }
  });
}
```

Wire it in providers, the settings view model, the settings route factory, and Fixture.

- [ ] **Step 4: Run tests**

Run: `flutter test test/features/budget test/features/profile`
Expected: PASS

---

### Task 5: Settings UI and cycle-aware budget browser

**Files:**
- Modify: `lib/features/profile/presentation/menu/settings_view.dart`
- Modify: `lib/features/profile/presentation/settings_viewmodel.dart`
- Modify: `lib/features/budget/presentation/widgets/month_widget.dart`
- Modify: `lib/features/budget/presentation/budget_viewmodel.dart`
- Modify: `lib/features/budget/presentation/budget_view.dart`
- Test: `test/features/budget/budget_test.dart`

**Interfaces:**
- SettingsView reads `monthStartDay` and calls `setMonthStartDay`
- BudgetMonthNavigator takes `monthStartDay` and reports a date inside the selected cycle
- BudgetViewModel treats the current cycle by comparing `budgetPeriodRange` results, not calendar month numbers

- [ ] **Step 1: Write the failing test**

```dart
  test('the current cycle loads with today so weekly budgets stay visible', () async {
    await f.settings.setMonthStartDay(5);
    final now = DateTime(2026, 2, 3);
    await f.saveBudget(Budget()..period = 'weekly'..planned = rs(100), now: now);
    await f.saveBudget(Budget()..planned = rs(1000), now: now);
    final model = BudgetViewModel(
      activeBudgets: f.activeBudgets,
      categories: f.categories,
      session: f.session,
      saveBudget: f.saveBudget,
      saveCategories: f.saveCategories,
      monthStartDay: () => f.settings.monthStartDay,
    );
    addTearDown(model.dispose);
    model.selectedDateTime = DateTime(2026, 1, 5);
    await model.loadBudgets.execute(DateTime(2026, 1, 5));
    expect(model.budgetList.map((d) => d.budget!.period), containsAll(['weekly', 'monthly']));
  });
```

On 3 Feb with start day 5, the current cycle started 5 Jan. Passing 5 Jan must still load with `now` when that date is in the current cycle.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/budget/budget_test.dart --name "current cycle"`
Expected: FAIL because load still compares calendar months.

- [ ] **Step 3: Implement UI and loading**

Settings Planning section ListTile opens a SimpleDialog of days 1–28.

BudgetMonthNavigator:

- Initial cycle is `budgetPeriodRange('monthly', DateTime.now(), monthStartDay: widget.monthStartDay)!`
- Header: `DateFormat('d MMM').format(start) + ' – ' + DateFormat('d MMM yyyy').format(end)`
- Previous/next move by one cycle start month
- Disable next when the displayed cycle is the current cycle
- `onMonthChanged(range.start)`

BudgetViewModel:

```dart
          final startDay = _monthStartDay();
          final selectedRange = budgetPeriodRange(
            'monthly',
            selected,
            monthStartDay: startDay,
          );
          final currentRange = budgetPeriodRange(
            'monthly',
            now,
            monthStartDay: startDay,
          );
          budgetList = await activeBudgets(
            selectedRange == currentRange ? now : selected,
          );
```

- [ ] **Step 4: Run tests and analyze**

Run: `flutter test test/features/budget test/features/home test/features/profile test/architecture/layering_test.dart`
Expected: PASS

Run: `dart analyze lib/features/budget lib/features/profile lib/app`
Expected: no issues

- [ ] **Step 5: Check on the emulator**

Run: `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json -d emulator-5554`

Open Settings, set Month cycle to 5, confirm the row shows `5th · 5th to 4th`. Open Budget and confirm the header shows the cycle range. Home Daily Funds should use the active period length.
