---
name: K-06 money use cases
overview: Finish K-06 by calculating budget spending from transactions, adding delete and category-change flows, and putting the remaining money rules in use cases.
todos:
  - id: rules
    content: "Task 1: Save the plan, share money rules, fix date ranges and record credit or debit"
    status: in_progress
  - id: periods
    content: "Task 2: Add EnsureBudgetPeriodsUseCase with carried-over category limits"
    status: pending
  - id: spending
    content: "Task 3: Calculate spending in GetActiveBudgetsUseCase and remove the stored total"
    status: pending
  - id: delete
    content: "Task 4: Add DeleteTransactionUseCase and validate transactions"
    status: pending
  - id: category
    content: "Task 5: Add SaveCategoryUseCase to correct balances when a category type changes"
    status: pending
  - id: ui
    content: "Task 6: Add delete and change-category controls and keep the home summary current"
    status: pending
  - id: verify
    content: "Task 7: Run the gate and coverage check, verify on a device, tick K-06"
    status: pending
isProject: false
---

# K-06 Money Logic Use Cases Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Creating, editing, deleting or recategorizing a transaction always leaves correct account balances and budget totals.

**Architecture:** `CreateTransactionsUseCase`, `UpdateTransactionUseCase` and a new `DeleteTransactionUseCase` each save the transaction, its balance change and any missing budget period in one database transaction, using one shared balance rule. `GetActiveBudgetsUseCase` calculates "spent" from the transactions in each budget period, and the stored `spent` columns are dropped.

**Tech Stack:** Flutter, Dart 3.7+, Drift 2.x (SQLite), provider, go_router, `flutter_test` with the in-memory `Fixture`.

## Where K-06 stands

The architecture refactor already fixed problems C, D and E in the domain layer. Create and update are atomic, the orphan row is gone, and edits correct the balance. What remains:

- `spent` is still a stored running total, and three code paths fill it with different rules. A budget with no categories ignores every expense added after it was created. Adding a category can count the same expense twice.
- There is no way to delete a transaction, and the edit form cannot change its category.
- `getBetween` excludes its bounds, so first-day, last-day and all daily-budget expenses can be missed.
- `transactionType` is always `debit`, so the Credit filter finds nothing.
- A new budget period is created only when no budget at all is active, and it loses its category limits.
- Changing a category from debit to credit leaves past balance effects in place, and a later edit reverses them the wrong way.
- The home summary stays stale after a transaction changes from the home screen.

## Decisions to review

- **What counts as spent.** With no categories set, a budget counts all debit and debt transactions in its period. With categories set, it counts only those categories, including savings or investment categories you picked. Credit never counts. This keeps both existing test expectations.
- **Manual "Adjust Budget" sheet.** It overwrites `spent`, which calculated spending cannot support. It is removed together with `BudgetDetailViewModel`.
- **Separate use cases.** Create, update and delete stay one use case each, matching the rest of the app. They share one balance rule.
- **Rollover.** A missing period is created per budget for the current period, copying the previous period's category limits. Browsing past or future months creates nothing.
- **Schema.** Version 2 drops both `spent` columns. The commit has no `!` because the Drift schema has not shipped and the migration keeps all transactions.

## Use case review

Rule from [README.md](README.md): add a use case when an action coordinates several repositories or holds a business rule.

New:

- `DeleteTransactionUseCase`: reverses the balance and soft-deletes in one transaction.
- `GetActiveBudgetsUseCase`: combines budgets and transactions into calculated spending.
- `EnsureBudgetPeriodsUseCase`: replaces `ApplyTransactionToBudgetsUseCase` and owns rollover.
- `SaveCategoryUseCase`: corrects balances and recorded directions when a category's type changes.

Updated: `CreateTransactionsUseCase`, `UpdateTransactionUseCase`, `SaveBudgetUseCase`, `SaveBudgetCategoriesUseCase`, `GetBudgetSummaryUseCase`.

Checked and left alone:

- Account save, onboarding categories, consent, app lock, budget alert switch, sign out and remote account deletion are single repository calls.
- Feedback validation and transaction list filtering are form and view concerns.
- The reminder toggle belongs in `ScheduleReminderUseCase`. K-10 rewrites that behavior, so it waits until then.
- Capture, quick add, export and sync will need use cases when those backlog items start.

```mermaid
flowchart TD
  Form[TransactionViewModel] --> Create[CreateTransactionsUseCase]
  Form --> Update[UpdateTransactionUseCase]
  Detail[TransactionDetailViewModel] --> Delete[DeleteTransactionUseCase]
  Create --> Effect[applyBalanceEffect]
  Update --> Effect
  Delete --> Effect
  Create --> Ensure[EnsureBudgetPeriodsUseCase]
  Update --> Ensure
  BudgetVM[BudgetViewModel] --> Active[GetActiveBudgetsUseCase]
  HomeVM[HomeViewModel] --> Summary[GetBudgetSummaryUseCase]
  Summary --> Active
  Active --> Ensure
  CatVM[CategoryViewModel] --> SaveCat[SaveCategoryUseCase]
```

## Global Constraints

- Money stays integer paise through `Money`. Deletes set `deleted_at` and `updated_at`.
- `domain/` never imports Flutter, Drift, `data/` or `presentation/`. `presentation/` never imports Drift or `data/`.
- Every multi-write action runs inside one `RunInTransaction`. Throw `Exception` subclasses so `Command` reports them.
- Register use cases in [lib/app/di/app_providers.dart](lib/app/di/app_providers.dart), wire ViewModels in [lib/app/router/app_router.dart](lib/app/router/app_router.dart), and mirror both in [test/support/fixture.dart](test/support/fixture.dart).
- Each task ends green: `flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test`.
- Money and budget code reaches at least 90% line coverage (K-07).
- Conventional Commits, staging files by path. Run commands from the repo root in bash. Use `package:kuber/...` imports; snippets below omit them.

## File Structure

Create:

- `lib/features/budget/domain/budget_spending.dart`: the rule for what counts as spent
- `lib/features/budget/domain/ensure_budget_periods_use_case.dart`
- `lib/features/budget/domain/get_active_budgets_use_case.dart`
- `lib/features/transaction/domain/delete_transaction_use_case.dart`
- `lib/features/category/domain/save_category_use_case.dart`
- `lib/features/transaction/presentation/transaction_detail_viewmodel.dart`
- Tests: `test/features/budget/budget_spending_test.dart`, `test/features/category/save_category_use_case_test.dart`, `test/features/transaction/transaction_detail_test.dart`

Delete: [lib/features/budget/domain/apply_transaction_to_budgets_use_case.dart](lib/features/budget/domain/apply_transaction_to_budgets_use_case.dart), [lib/features/budget/presentation/budget_detail_viewmodel.dart](lib/features/budget/presentation/budget_detail_viewmodel.dart).

---

### Task 1: Shared money rules and date ranges

**Files:**
- Modify: [lib/features/transaction/domain/balance_delta.dart](lib/features/transaction/domain/balance_delta.dart), [lib/features/transaction/domain/transaction_repository.dart](lib/features/transaction/domain/transaction_repository.dart), [lib/features/transaction/data/drift_transaction_repository.dart](lib/features/transaction/data/drift_transaction_repository.dart), [lib/features/budget/domain/budget_period.dart](lib/features/budget/domain/budget_period.dart), both transaction use cases, and every `getBetween` caller
- Modify: [lib/features/category/domain/category_repository.dart](lib/features/category/domain/category_repository.dart), [test/support/fixture.dart](test/support/fixture.dart)
- Test: `test/features/transaction/transaction_repository_test.dart`, `test/features/budget/budget_period_test.dart`, `test/features/home/home_test.dart`

**Interfaces:**
- Produces: `String transactionTypeFor(CategoryType? type)`, `Future<void> applyBalanceEffect(AccountRepository accounts, Transaction tx, {bool reverse = false})`, `Future<List<Transaction>> getInDays(DateTime firstDay, DateTime lastDay, {required String userId})`, `class CategoryNotFoundException`, `DateTime nextDay(DateTime)`, `int daysLeft(DateTime from, DateTime to)`.

- [ ] **Step 1: Branch and save this plan**

```bash
git switch -c feat/k-06-money-logic
# copy this plan to docs/superpowers/plans/2026-12-30-money-logic.md
git add docs/superpowers/plans/2026-12-30-money-logic.md
git commit -m "docs: add money logic plan"
```

- [ ] **Step 2: Write the failing tests**

```dart
test('getInDays includes both whole days', () async {
  final rent = await f.addCategory();
  for (final at in [
    DateTime(2026, 1, 31, 23, 59),
    DateTime(2026, 2, 1),
    DateTime(2026, 2, 28, 23, 59),
    DateTime(2026, 3, 1),
  ]) {
    await f.addRawTransaction(rent, 10, at: at);
  }
  final rows = await f.transactions.getInDays(
    DateTime(2026, 2, 1), DateTime(2026, 2, 28), userId: f.userId);
  expect(rows, hasLength(2));
});

test('records the direction and rejects unknown categories', () async {
  final cash = await f.addAccount();
  final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
  TransactionDraft draft(String c) => TransactionDraft(
      accountId: cash.id, categoryId: c, amount: rs(10), createdAt: f.midMonth);
  final tx = await f.transactions.create(draft(pay.id), userId: f.userId);
  expect(tx.transactionType, 'credit');
  await expectLater(
    f.transactions.create(draft('missing'), userId: f.userId),
    throwsA(isA<CategoryNotFoundException>()),
  );
});
```

In `budget_period_test.dart`: `expect(daysLeft(DateTime(2026, 12, 27, 22), DateTime(2026, 12, 31)), 5);` and `expect(daysLeft(DateTime(2027), DateTime(2026, 12, 31)), 1);`. In the existing home summary test, also query at `now.add(const Duration(hours: 10))` and expect `dailyAverage` of `rs(120)`.

- [ ] **Step 3: Run** `flutter test test/features/transaction test/features/budget test/features/home`. Expected: compile failure on the missing names.

- [ ] **Step 4: Implement**

```dart
// balance_delta.dart, below the existing balanceDelta
String transactionTypeFor(CategoryType? type) =>
    type == CategoryType.credit ? 'credit' : 'debit';

/// Moves [tx]'s account by its effect, or undoes that with [reverse].
Future<void> applyBalanceEffect(
  AccountRepository accounts,
  Transaction tx, {
  bool reverse = false,
}) async {
  final account = tx.account;
  final delta = balanceDelta(tx.category?.type, tx.amount);
  if (account == null || delta == Money.zero) return;
  await accounts.adjustBalance(account.id, reverse ? -delta : delta);
}
```

```dart
// budget_period.dart
DateTime nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// Calendar days from [from] through [to], counting both. Never below 1.
int daysLeft(DateTime from, DateTime to) {
  final days = DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays + 1;
  return days < 1 ? 1 : days;
}
// weekly:
final start = DateTime(day.year, day.month, day.day - (day.weekday - 1));
return (start: start, end: DateTime(start.year, start.month, start.day + 6));
```

```dart
// drift_transaction_repository.dart replaces getBetween
Future<List<Transaction>> getInDays(DateTime firstDay, DateTime lastDay,
        {required String userId}) =>
    _query(_ofUser(userId) &
        _db.transactions.createdAt
            .isBiggerOrEqualValue(_instant.toSql(startOfDay(firstDay))) &
        _db.transactions.createdAt
            .isSmallerThanValue(_instant.toSql(nextDay(lastDay)))).get();

// in _save
if (category == null) throw CategoryNotFoundException(draft.categoryId);
// ...
..transactionType = transactionTypeFor(category.type)
```

`CategoryNotFoundException` copies the shape of `AccountNotFoundException`. Use `applyBalanceEffect` in both transaction use cases. Rename the budget callers to `getInDays`. In `GetBudgetSummaryUseCase` call `getInDays(today, today, userId: userId)` and `daysLeft(at, budget.endDate)`. `Fixture.addRawTransaction` sets `transactionType`.

- [ ] **Step 5: Gate, then commit** `fix(budget): count expenses on the first and last day of a period`

---

### Task 2: Budget period rollover

**Files:**
- Create: `lib/features/budget/domain/ensure_budget_periods_use_case.dart`
- Modify: [lib/features/budget/domain/budget_repository.dart](lib/features/budget/domain/budget_repository.dart), [lib/features/budget/data/drift_budget_repository.dart](lib/features/budget/data/drift_budget_repository.dart), [lib/features/budget/domain/apply_transaction_to_budgets_use_case.dart](lib/features/budget/domain/apply_transaction_to_budgets_use_case.dart)
- Test: `test/features/budget/budget_test.dart`

**Interfaces:**
- Produces: `EnsureBudgetPeriodsUseCase({required BudgetRepository budgets, required RunInTransaction runInTransaction})` with `Future<void> call(DateTime date, {required String userId, DateTime? now})`; `Future<List<CategoryWiseBudget>> BudgetRepository.previousCategories(String templateId, {required DateTime before})`.

- [ ] **Step 1: Write the failing tests**

```dart
test('rollover copies the previous limits and runs once', () async {
  final rent = await f.addCategory();
  final id = await f.budgets.saveTemplate(
      Budget()..planned = rs(800), userId: f.userId);
  final old = await f.budgets.savePeriodBudget(
    UserBudget()
      ..planned = rs(800)
      ..startDate = DateTime(2026, 11, 1)
      ..endDate = DateTime(2026, 11, 30),
    templateId: id, userId: f.userId);
  await f.budgets.saveCategory(old, limit(rent, 300),
      spent: Money.zero, userId: f.userId);
  final now = DateTime(2026, 12, 10);
  await f.ensurePeriods(now, userId: f.userId, now: now);
  await f.ensurePeriods(now, userId: f.userId, now: now);
  final d = (await f.budgets.getActive(now, userId: f.userId)).single;
  expect(d.userBudget.planned, rs(800));
  expect(d.categoryBudget!.single.categoryBudget.planned, rs(300));
});

test('each template rolls over even when another is active', () async {
  final now = DateTime(2026, 12, 10);
  await f.budgets.saveTemplate(Budget()..period = 'yearly', userId: f.userId);
  await f.ensurePeriods(now, userId: f.userId, now: now);
  await f.budgets.saveTemplate(Budget()..period = 'weekly', userId: f.userId);
  await f.ensurePeriods(now, userId: f.userId, now: now);
  expect(await f.budgets.getActive(now, userId: f.userId), hasLength(2));
});

test('other periods are not created', () async {
  await f.budgets.saveTemplate(Budget(), userId: f.userId);
  await f.ensurePeriods(DateTime(2027, 2, 1),
      userId: f.userId, now: DateTime(2026, 12, 10));
  expect(await f.count(f.db.userBudgets), 0);
});
```

- [ ] **Step 2: Run** `flutter test test/features/budget/budget_test.dart`. Expected: compile failure.

- [ ] **Step 3: Implement**

```dart
Future<void> call(DateTime date, {required String userId, DateTime? now}) =>
    _runInTransaction(() async {
      final today = now ?? DateTime.now();
      final covered = {
        for (final d in await _budgets.getActive(date, userId: userId))
          d.budget?.id,
      };
      for (final template in await _budgets.getTemplates(userId)) {
        if (covered.contains(template.id)) continue;
        final range = budgetPeriodRange(template.period, date);
        if (range == null || range != budgetPeriodRange(template.period, today)) {
          continue;
        }
        final carried =
            await _budgets.previousCategories(template.id, before: range.start);
        final id = await _budgets.savePeriodBudget(
          UserBudget()
            ..planned = template.planned
            ..startDate = range.start
            ..endDate = range.end,
          templateId: template.id,
          userId: userId,
        );
        for (final c in carried) {
          await _budgets.saveCategory(
            id,
            CategoryBudgetData(
                categoryData: c.category, budget: c.categoryBudget.planned),
            spent: Money.zero, // removed in Task 3
            userId: userId,
          );
        }
      }
    });
```

```dart
// drift_budget_repository.dart
Future<List<CategoryWiseBudget>> previousCategories(String templateId,
    {required DateTime before}) async {
  final row = await (_db.select(_db.userBudgets)
        ..where((t) =>
            t.budgetId.equals(templateId) &
            t.endDate.isSmallerThanValue(_day.toSql(before)) &
            t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.endDate)])
        ..limit(1))
      .getSingleOrNull();
  return row == null ? [] : _categories(row.id);
}
```

Until Task 3 removes it, `ApplyTransactionToBudgetsUseCase` takes `ensurePeriods` and calls it in place of its creation loop.

- [ ] **Step 4: Gate, then commit** `fix(budget): roll over every budget with its category limits`

---

### Task 3: Calculate spending from transactions

**Files:**
- Create: `lib/features/budget/domain/budget_spending.dart`, `lib/features/budget/domain/get_active_budgets_use_case.dart`
- Modify: all of `lib/features/budget/domain/`, [lib/features/budget/data/drift_budget_repository.dart](lib/features/budget/data/drift_budget_repository.dart), both transaction use cases, [lib/features/home/domain/get_budget_summary_use_case.dart](lib/features/home/domain/get_budget_summary_use_case.dart), [lib/features/budget/presentation/budget_viewmodel.dart](lib/features/budget/presentation/budget_viewmodel.dart), [lib/features/budget/presentation/budget_detail_view.dart](lib/features/budget/presentation/budget_detail_view.dart), [lib/product/db/tables.dart](lib/product/db/tables.dart), [lib/product/db/mappers.dart](lib/product/db/mappers.dart), [lib/product/db/app_database.dart](lib/product/db/app_database.dart)
- Delete: the two files listed under File Structure
- Test: `test/features/budget/budget_spending_test.dart`, `budget_test.dart`, `transaction_use_cases_test.dart`, `home_test.dart`, `home_view_test.dart`, `test/product/db/app_database_test.dart`

**Interfaces:**
- Consumes: everything produced in Tasks 1 and 2.
- Produces: `bool countsToward(BudgetDetails, Transaction)`, `void fillSpending(BudgetDetails, Iterable<Transaction>)`, `GetActiveBudgetsUseCase({budgets, transactions, ensurePeriods, session})` with `Future<List<BudgetDetails>> call(DateTime date, {DateTime? now})`, `saveCategory(String userBudgetId, CategoryBudgetData data, {required String userId})`, `GetBudgetSummaryUseCase({activeBudgets, transactions, session})`, and `ensurePeriods` in place of `applyToBudgets` on both transaction use cases.

- [ ] **Step 1: Write the failing tests** in `budget_spending_test.dart`

```dart
Future<Money> spent() async => (await f.activeBudget()).userBudget.spent;

test('an open budget counts debit and debt only', () async {
  await f.addBudget();
  for (final type in CategoryType.values) {
    await f.addRawTransaction(await f.addCategory(name: type.name, type: type), 10);
  }
  expect(await spent(), rs(20));
});

test('a budget with categories counts only those, without credit', () async {
  final rent = await f.addCategory();
  final fund = await f.addCategory(name: 'Fund', type: CategoryType.savings);
  final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
  await f.addBudget(tracked: [rent, fund, pay]);
  for (final c in [rent, fund, pay, await f.addCategory(name: 'Food')]) {
    await f.addRawTransaction(c, 10);
  }
  final d = await f.activeBudget();
  expect(d.userBudget.spent, rs(20));
  expect(d.categoryBudget!.map((c) => c.categoryBudget.spent),
      [rs(10), rs(10), rs(0)]);
});

test('daily budgets count the whole day', () async {
  final rent = await f.addCategory();
  await f.saveBudget(Budget()..period = 'daily'..planned = rs(100));
  final now = DateTime.now();
  await f.addRawTransaction(rent, 30,
      at: DateTime(now.year, now.month, now.day, 23, 59));
  final d = (await f.activeBudgets(now)).single;
  expect(d.userBudget.spent, rs(30));
});
```

Add to `transaction_use_cases_test.dart`, giving `draft` an optional `DateTime? at`:

```dart
test('changing the category moves the spending', () async {
  final pay = await f.addCategory(name: 'Pay', type: CategoryType.credit);
  final id = await seedTransaction(amount: 200);
  await f.updateTransaction(id, draft(amount: 200, categoryId: food));
  final limits = {
    for (final c in (await f.activeBudget()).categoryBudget!)
      c.category.id: c.categoryBudget.spent,
  };
  expect(limits, {rent: rs(0), food: rs(200)});
  await f.updateTransaction(id, draft(amount: 200, categoryId: pay.id));
  expect(await balance(), rs(1200));
  expect(await spent(), rs(0));
});

test('moving the date out of the period removes the spending', () async {
  final id = await seedTransaction(amount: 200);
  final before = DateTime(f.midMonth.year, f.midMonth.month - 1, 15);
  await f.updateTransaction(id, draft(amount: 200, at: before));
  expect(await spent(), rs(0));
  expect(await balance(), rs(800));
});

test('a failed edit keeps the old values', () async {
  final id = await seedTransaction(amount: 200);
  await expectLater(f.updateTransaction(id, draft(amount: 500, account: 'missing')),
      throwsException);
  expect(await balance(), rs(800));
  expect(await spent(), rs(200));
});
```

- [ ] **Step 2: Run** `flutter test test/features/budget/budget_spending_test.dart`. Expected: compile failure.

- [ ] **Step 3: Add the spending rule and the read use case**

```dart
bool countsToward(BudgetDetails details, Transaction tx) {
  final category = tx.category;
  final type = category?.type;
  if (category == null || type == null || type == CategoryType.credit) {
    return false;
  }
  final b = details.userBudget;
  if (tx.createdAt.isBefore(startOfDay(b.startDate)) ||
      !tx.createdAt.isBefore(nextDay(b.endDate))) {
    return false;
  }
  final tracked = details.categoryBudget ?? const <CategoryWiseBudget>[];
  if (tracked.isEmpty) {
    return type == CategoryType.debit || type == CategoryType.debt;
  }
  return tracked.any((c) => c.category.id == category.id);
}

void fillSpending(BudgetDetails details, Iterable<Transaction> rows) {
  final byCategory = <String, Money>{};
  var total = Money.zero;
  for (final tx in rows.where((tx) => countsToward(details, tx))) {
    final id = tx.category!.id;
    byCategory[id] = (byCategory[id] ?? Money.zero) + tx.amount;
    total += tx.amount;
  }
  details.userBudget.spent = total;
  for (final c in details.categoryBudget ?? const <CategoryWiseBudget>[]) {
    c.categoryBudget.spent = byCategory[c.category.id] ?? Money.zero;
  }
}
```

```dart
// GetActiveBudgetsUseCase
Future<List<BudgetDetails>> call(DateTime date, {DateTime? now}) async {
  final userId = _session.userId;
  await _ensurePeriods(date, userId: userId, now: now);
  final active = await _budgets.getActive(date, userId: userId);
  if (active.isEmpty) return active;
  final starts = active.map((d) => d.userBudget.startDate).toList()..sort();
  final ends = active.map((d) => d.userBudget.endDate).toList()..sort();
  final rows =
      await _transactions.getInDays(starts.first, ends.last, userId: userId);
  for (final details in active) {
    fillSpending(details, rows);
  }
  return active;
}
```

`spent` stays on the `UserBudget` and `CategoryBudget` models as a calculated field, so the budget widgets need no change.

- [ ] **Step 4: Switch the callers**

- Create and update: replace `_applyToBudgets(...)` with `await _ensurePeriods(tx.createdAt, userId: userId);` after the save. Update drops its `session` dependency and uses `updated.userId`.
- `SaveBudgetUseCase` and `SaveBudgetCategoriesUseCase`: drop `transactions` and all spending sums.
- `GetBudgetSummaryUseCase`: read `_activeBudgets(at, now: at)` and sum today's rows where `countsToward(details, tx)`.
- `BudgetViewModel`: take `GetActiveBudgetsUseCase activeBudgets` in place of `budgets`. Load `date ?? _selectedDateTime`, using now when that date is in the current month. Leave credit categories out of `categoryList`.
- `Fixture.activeBudget()` reads through `activeBudgets`.

- [ ] **Step 5: Remove the stored total**

- Delete `addSpend`, `setSpent`, `_changeSpent` and the `spent` argument of `saveCategory`.
- Delete the `spent` columns in `tables.dart` and their mapper lines, then run `dart run build_runner build`.
- In `budget_detail_view.dart` delete the `actions` block (lines 129-281), extend plain `State<BudgetDetail>`, dispose `_controller`, and show `daysLeft(DateTime.now(), ub.endDate)`. Use `pageRoute` for `Routes.budgetDetail`.

```dart
int get schemaVersion => 2;

MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from < 2) {
      await m.dropColumn(userBudgets, 'spent');
      await m.dropColumn(categoryBudgets, 'spent');
      await customStatement(
        "UPDATE transactions SET transaction_type = 'credit' WHERE category_id IN "
        "(SELECT id FROM categories WHERE type = 'credit')",
      );
    }
  },
  beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
);
```

- [ ] **Step 6: Update old tests and add a migration test.** Remove tests for `addSpend`, `setSpent`, `applyToBudgets` and `BudgetDetailViewModel`. In `home_test.dart` replace `setSpent(400)` and seed 300 on the previous day. For the migration, create a file database, add `spent INTEGER NOT NULL DEFAULT 0` to both tables, insert a credit category with a `debit` transaction, set `PRAGMA user_version = 1`, reopen, and expect no `spent` column and `transaction_type = 'credit'`.

- [ ] **Step 7: Gate, then commit** `fix(budget): calculate spending from transactions`

---

### Task 4: Delete and validate transactions

**Files:**
- Create: `lib/features/transaction/domain/delete_transaction_use_case.dart`
- Modify: transaction repository and its Drift implementation, [lib/features/transaction/domain/transaction_draft.dart](lib/features/transaction/domain/transaction_draft.dart), create and update use cases
- Test: `test/features/transaction/transaction_use_cases_test.dart`

**Interfaces:**
- Produces: `Future<void> TransactionRepository.delete(String id)`, `void TransactionDraft.validate()`, `DeleteTransactionUseCase({required TransactionRepository transactions, required AccountRepository accounts, required RunInTransaction runInTransaction})` with `Future<void> call(String id)`.

- [ ] **Step 1: Write the failing tests**

```dart
test('deleting restores balance and budget once', () async {
  final id = await seedTransaction(amount: 200);
  await f.deleteTransaction(id);
  expect(await balance(), rs(1000));
  expect(await spent(), rs(0));
  expect(await f.transactions.get(id), isNull);
  final row = await f.db.select(f.db.transactions).getSingle();
  expect(row.deletedAt, isNotNull);
  await expectLater(f.deleteTransaction(id),
      throwsA(isA<TransactionNotFoundException>()));
  expect(await balance(), rs(1000));
});

test('amounts must be positive', () async {
  await expectLater(create([draft(amount: 0)]), throwsFormatException);
  final id = await seedTransaction(amount: 10);
  await expectLater(
      f.updateTransaction(id, draft(amount: -5)), throwsFormatException);
  expect(await balance(), rs(990));
});
```

- [ ] **Step 2: Run** `flutter test test/features/transaction/transaction_use_cases_test.dart`. Expected: compile failure.

- [ ] **Step 3: Implement**

```dart
// TransactionDraft
void validate() {
  if (!(amount > Money.zero)) {
    throw const FormatException('Amount must be greater than zero');
  }
}

// DriftTransactionRepository
Future<void> delete(String id) async {
  final now = Value(DateTime.now());
  final changed = await (_db.update(_db.transactions)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
      .write(TransactionsCompanion(deletedAt: now, updatedAt: now));
  if (changed == 0) throw TransactionNotFoundException(id);
}

// DeleteTransactionUseCase
Future<void> call(String id) => _runInTransaction(() async {
      final tx = await _transactions.get(id);
      if (tx == null) throw TransactionNotFoundException(id);
      await applyBalanceEffect(_accounts, tx, reverse: true);
      await _transactions.delete(id);
    });
```

Call `draft.validate()` first inside the create loop and the update transaction.

- [ ] **Step 4: Gate, then commit** `feat(transaction): add deleting transactions`

---

### Task 5: Keep balances right when a category type changes

**Files:**
- Create: `lib/features/category/domain/save_category_use_case.dart`
- Modify: transaction repository and its Drift implementation, [lib/features/category/presentation/category_viewmodel.dart](lib/features/category/presentation/category_viewmodel.dart)
- Test: `test/features/category/save_category_use_case_test.dart`, `category_viewmodel_test.dart`

**Interfaces:**
- Produces: `Future<List<Transaction>> getForCategory(String categoryId, {required String userId})`, `Future<void> setTransactionType(String categoryId, String type, {required String userId})`, `SaveCategoryUseCase({required CategoryRepository categories, required TransactionRepository transactions, required AccountRepository accounts, required SessionRepository session, required RunInTransaction runInTransaction})` with `Future<void> call(Category category)`.

- [ ] **Step 1: Write the failing test**

```dart
test('changing debit to credit corrects past transactions', () async {
  final cash = await f.addAccount(balance: 1000);
  final c = await f.addCategory();
  await f.addBudget();
  final draft = TransactionDraft(
      accountId: cash.id, categoryId: c.id, amount: rs(200), createdAt: f.midMonth);
  await f.createTransactions([draft]);

  await f.saveCategory(c..type = CategoryType.credit);
  final tx = (await f.transactions.watchAll(f.userId).first).single;
  expect((await f.account(cash.id)).balance, rs(1200));
  expect(tx.transactionType, 'credit');
  expect((await f.activeBudget()).userBudget.spent, rs(0));

  await f.deleteTransaction(tx.id);
  expect((await f.account(cash.id)).balance, rs(1000));
});
```

Add a second test: renaming a category leaves its transactions' `updatedAt` unchanged.

- [ ] **Step 2: Run** `flutter test test/features/category`. Expected: compile failure.

- [ ] **Step 3: Implement.** `getForCategory` reuses `_query`. `setTransactionType` updates `transactionType` and `updatedAt` on that category's live rows.

```dart
Future<void> call(Category category) => _runInTransaction(() async {
      final userId = _session.userId;
      // Read the stored type: the form edits the same object in place.
      final old = (await _categories.getAll(userId))
          .where((c) => c.id == category.id)
          .firstOrNull;
      await _categories.save(category, userId: userId);
      if (old == null || old.type == category.type) return;

      final totals = <String, Money>{};
      for (final tx
          in await _transactions.getForCategory(category.id, userId: userId)) {
        final id = tx.account?.id;
        if (id == null) continue;
        final change = balanceDelta(category.type, tx.amount) -
            balanceDelta(old.type, tx.amount);
        totals[id] = (totals[id] ?? Money.zero) + change;
      }
      for (final MapEntry(key: id, value: change) in totals.entries) {
        if (change != Money.zero) await _accounts.adjustBalance(id, change);
      }
      final type = transactionTypeFor(category.type);
      if (type != transactionTypeFor(old.type)) {
        await _transactions.setTransactionType(category.id, type, userId: userId);
      }
    });
```

`CategoryViewModel` takes `SaveCategoryUseCase saveCategory` and saves through it.

- [ ] **Step 4: Gate, then commit** `fix(category): correct balances when a category type changes`

---

### Task 6: Delete, change category and a current home summary

**Files:**
- Create: `lib/features/transaction/presentation/transaction_detail_viewmodel.dart`
- Modify: [lib/features/transaction/presentation/transaction_detail_view.dart](lib/features/transaction/presentation/transaction_detail_view.dart), [lib/features/transaction/presentation/transaction_form.dart](lib/features/transaction/presentation/transaction_form.dart), [lib/features/transaction/presentation/transaction_viewmodel.dart](lib/features/transaction/presentation/transaction_viewmodel.dart), [lib/features/home/presentation/home_viewmodel.dart](lib/features/home/presentation/home_viewmodel.dart)
- Test: `test/features/transaction/transaction_detail_test.dart`, `transaction_form_test.dart`, `transaction_use_cases_test.dart`, `test/features/home/home_test.dart`

**Interfaces:**
- Consumes: `DeleteTransactionUseCase`.
- Produces: `TransactionDetailViewModel({required DeleteTransactionUseCase deleteTransaction})` with `Command1<void, String> delete`; `void TransactionViewModel.changeCategory(Category category, Map<String, dynamic> form)`.

- [ ] **Step 1: Write the failing tests**

```dart
test('changing the category in the edit form keeps the entry', () async {
  final id = await seedTransaction(amount: 200);
  final model = viewModel();
  await model.initForm.execute(await f.transactions.get(id));
  model.changeCategory(await f.category(food), {'amount': '₹250'});
  expect(model.step, 1);
  expect(model.selectedCategories.single.id, food);
  expect(model.currentEntry['category'], food);
  expect(model.currentEntry['amount'], '₹250');
  expect(model.currentEntry['account'], accountId);
});
```

In `home_test.dart`: add a budget, load the summary, add a raw 100 expense, wait until `model.summary!.remaining == rs(900)` (poll up to 1 second).

In `transaction_detail_test.dart`: host `TransactionDetail` in a `GoRouter` under `ToastificationWrapper`, pushed over a placeholder home page. Tap the `Delete` tooltip, confirm with the `Delete` text button, pump with `runAsync` as `transaction_form_test.dart` does, and expect the home page and a restored balance. A second test cancels and expects the transaction to remain.

In `transaction_form_test.dart`: tap `Change category`, pick a second category, and expect its name in the title with `₹200` and `Landlord` still filled in.

- [ ] **Step 2: Run** `flutter test test/features/transaction test/features/home`. Expected: failure.

- [ ] **Step 3: Implement delete**

`TransactionDetailViewModel` binds `Command1((id) => guard(() => deleteTransaction(id)))`. Switch `Routes.transactionDetail` to `viewModelRoute<TransactionDetailViewModel>`. Add an `IconButton(tooltip: 'Delete', icon: Icon(SolarIconsBold.trashBin2))` to the app bar:

```dart
Future<void> _delete(BuildContext context) async {
  final command = context.read<TransactionDetailViewModel>().delete;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete transaction?'),
      content: const Text('Your account balance and budgets will be updated.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
      ],
    ),
  );
  if (confirmed != true) return;
  await command.execute(transaction.id);
  if (!context.mounted) return;
  if (command.completed) {
    showToast('Transaction deleted');
    context.pop();
  } else if (command.error) {
    showToast('Failed to delete transaction');
  }
}
```

- [ ] **Step 4: Implement category change**

```dart
void changeCategory(Category category, Map<String, dynamic> form) {
  final entry = {...entries.single, ...form, 'category': category.id};
  entries
    ..clear()
    ..add(entry);
  selectedCategories
    ..clear()
    ..add(category);
  _step = 1;
  notifyListeners();
}
```

In edit mode only, the form:

- adds an app bar `IconButton(tooltip: 'Change category', icon: Icon(Icons.swap_horiz))` that saves `formKey.currentState!.instantValue` in a `State` field and sets `model.step = 0`;
- titles the grid "Change category", marks selection by id, hides the Next button, and on tap calls `changeCategory` then `_patchForm()`;
- rejects zero with the validator `(v) => (Money.tryParse(v ?? '') ?? Money.zero) > Money.zero ? null : ''`, which applies in create mode too.

- [ ] **Step 5: Keep the home summary current**

```dart
String? _period;
bool _stale = false;
final _watching = <StreamSubscription<Object?>>[];

Future<BudgetSummary?> _loadSummary(String period) async {
  _period = period;
  if (_watching.isEmpty) {
    _watching.addAll([
      _transactions.watchRecent(_session.userId).skip(1).listen((_) => _refresh()),
      _budgets.watchTemplates(_session.userId).skip(1).listen((_) => _refresh()),
    ]);
  }
  cardContent ??= cardContentFor(
      (await _users.get(_session.userId))?.personaType ?? '');
  do {
    _stale = false;
    summary = await _getBudgetSummary(period);
  } while (_stale);
  return summary;
}

void _refresh() {
  if (loadSummary.running) {
    _stale = true;
  } else {
    loadSummary.execute(_period!);
  }
}

@override
void dispose() {
  for (final s in _watching) {
    s.cancel();
  }
  super.dispose();
}
```

- [ ] **Step 6: Gate, then commit** `feat(transaction): delete transactions and change their category`

---

### Task 7: Final check

- [ ] **Step 1: Run the gate with coverage**

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test --coverage
awk -F'[:,]' '/^SF:/{f=$2; gsub(/\\/,"/",f)} /^DA:/ && f ~ /(core\/money\/money.dart|features\/(transaction|budget|category)\/(domain|data)\/|get_budget_summary)/ {t++; if ($3>0) h++} END{printf "%.1f%%\n", 100*h/t}' coverage/lcov.info
```

Expected: all tests pass and coverage is at least 90%. Add tests for any uncovered branch if it is lower.

- [ ] **Step 2: Confirm nothing writes a stored total.** `git grep -n -E "addSpend|setSpent|getBetween|ApplyTransactionToBudgets" -- lib test` prints nothing.

- [ ] **Step 3: Check on a device.** `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`

1. Add an account with 1000 and a monthly budget of 500 with no categories.
2. Add a 200 expense. Balance 800, budget spent 200, and the home card updates on return.
3. Edit it to 300. Balance 700, spent 300.
4. Change its category to a credit one. Balance 1300, spent 0, and the Credit filter finds it.
5. Delete it. Balance 1000.
6. Set categories on the budget and confirm only those count.

If no device is connected, report this step as not done.

- [ ] **Step 4:** Run `trail build`. Tick K-06 in [backlog.md](backlog.md) once Steps 1-3 pass.

## Not included

- Deriving account balances from transactions. Balances stay stored and adjusted atomically, as K-06 describes.
- An entry point to edit an existing budget, and saving the budget alert slider (K-10).
- Deleting accounts, categories or budgets.

## Spec coverage

- One atomic write for expense, balance and budget effect: Tasks 1, 2 and 4.
- Spent calculated from expenses: Task 3.
- Create, edit, delete and category change: Tasks 3-6.
- Other use cases the app needs: the review above and Tasks 2-5.
