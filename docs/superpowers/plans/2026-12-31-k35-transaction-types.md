# Transaction Types (K-35) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Record expense, income, transfer and refund so a card purchase followed by paying the card bill counts the spend once, and a refund reduces its original category.

**Architecture:** Add `TransactionKind` stored in the existing `transaction_type` column, and a nullable `to_account_id`. Transfers and refunds change balances without counting as new spending. Schema version becomes 3.

**Tech Stack:** Flutter, Drift, `flutter_test` with the in-memory `Fixture`.

## Global Constraints

- Domain code must not import Flutter or Drift (`test/architecture/layering_test.dart`).
- Money and budget code keeps at least 90% coverage.
- Transfers have no category. Refunds keep the original category.
- Do not commit unless the user asks.

---

### Task 1: Schema v3 and transaction kind

**Files:**
- Create: `lib/product/db/schema/transaction_kind.dart`
- Modify: `lib/product/db/schema/transaction.schema.dart`, `lib/product/db/tables.dart`, `lib/product/db/app_database.dart`, `lib/product/db/mappers.dart`
- Test: `test/product/db/app_database_test.dart`

**Interfaces:**
- Produces: `enum TransactionKind { expense, income, transfer, refund }`
- Produces: `Transaction.kind` and `Transaction.toAccount`
- Produces: Drift column `transactions.toAccountId`

- [ ] **Step 1: Write the failing tests**

Extend the version-1 upgrade test. Before `PRAGMA user_version = 1`, keep the debit row and run `ALTER TABLE transactions DROP COLUMN to_account_id`. After reopening, expect `tx.kind == TransactionKind.income` and `tx.toAccountId == null`. Add a second test from version 2 where `'debit'` becomes `expense`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/product/db/app_database_test.dart`
Expected: FAIL, `TransactionKind` missing or `kind` not mapped.

- [ ] **Step 3: Implement schema v3**

```dart
/// Stored by name, so renaming a value needs a migration.
enum TransactionKind { expense, income, transfer, refund }
```

In `Transactions`, replace `transactionType` with `textEnum<TransactionKind>().named('transaction_type')()` and add `@ReferenceName('incomingTransfers') TextColumn get toAccountId => text().nullable().references(Accounts, #id)();`.

```dart
// app_database.dart, schemaVersion => 3
if (from < 3) {
  await m.addColumn(transactions, transactions.toAccountId);
  await customStatement(
    "UPDATE transactions SET transaction_type = "
    "CASE transaction_type WHEN 'credit' THEN 'income' ELSE 'expense' END",
  );
}
```

Map `kind` and `toAccount` in `mappers.dart`. Finish Tasks 1 and 2 together so call sites compile.

- [ ] **Step 4: Run `dart run build_runner build --delete-conflicting-outputs`**

---

### Task 2: Balance, spending and saving rules

**Files:**
- Modify: `lib/features/transaction/domain/balance_delta.dart`, `transaction_draft.dart`, `lib/features/transaction/data/drift_transaction_repository.dart`, `lib/features/budget/domain/budget_spending.dart`, `lib/features/category/domain/save_category_use_case.dart`, `lib/features/home/domain/get_budget_summary_use_case.dart`
- Test: `test/features/transaction/transaction_use_cases_test.dart`, `test/features/budget/budget_spending_test.dart`, `test/features/category/save_category_use_case_test.dart`, `test/support/fixture.dart`

**Interfaces:**
- Produces: `Money balanceDelta(TransactionKind kind, CategoryType? type, Money amount)`
- Produces: `TransactionKind kindFor(CategoryType? type)`
- Produces: `Money spendAmount(Transaction tx)`
- Consumes: `Transaction.kind`, `Transaction.toAccount`

- [ ] **Step 1: Write the failing tests**

```dart
test('a card purchase and its bill payment count the spend once', () async {
  final card = (await f.addAccount(balance: 0)).id;
  await create([draft(amount: 200, account: card)]);
  await create([
    TransactionDraft(
      kind: TransactionKind.transfer,
      accountId: accountId,
      toAccountId: card,
      amount: rs(200),
      createdAt: f.midMonth,
    ),
  ]);
  expect(await spent(), rs(200));
  expect(await balance(card), Money.zero);
  expect(await balance(), rs(800));
});

test('a refund reduces its category and returns the money', () async {
  await create([draft(amount: 200)]);
  await create([
    TransactionDraft(
      kind: TransactionKind.refund,
      accountId: accountId,
      categoryId: rent,
      amount: rs(50),
      createdAt: f.midMonth,
    ),
  ]);
  expect(await spent(), rs(150));
  expect(await balance(), rs(850));
});
```

Also test: deleting and editing a transfer restores both accounts; a transfer to the same account throws `FormatException`; a missing destination rolls everything back; changing a category's type leaves its refunds as refunds.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/transaction/transaction_use_cases_test.dart`
Expected: FAIL, `kind` / `toAccountId` missing.

- [ ] **Step 3: Implement the rules**

```dart
Money balanceDelta(TransactionKind kind, CategoryType? type, Money amount) =>
    switch (kind) {
      TransactionKind.transfer => -amount,
      TransactionKind.refund => amount,
      _ => switch (type) {
        null => Money.zero,
        CategoryType.credit => amount,
        _ => -amount,
      },
    };

TransactionKind kindFor(CategoryType? type) => type == CategoryType.credit
    ? TransactionKind.income
    : TransactionKind.expense;

Money spendAmount(Transaction tx) =>
    tx.kind == TransactionKind.refund ? -tx.amount : tx.amount;
```

`applyBalanceEffect` adjusts the source account, then for a transfer adjusts `tx.toAccount`. `TransactionDraft.categoryId` is nullable; add `kind` and `toAccountId`. Repository saves `draft.kind ?? kindFor(category.type)`, requires a category unless it is a transfer, rejects refunds on credit categories, and joins the destination account as `_db.alias(_db.accounts, 'to_accounts')`. Rename `setTransactionType` to `setKind`. Skip refunds when changing a category type.

- [ ] **Step 4: Run `flutter test`**

---

### Task 3: Transfer and refund screens

**Files:**
- Create: `lib/features/transaction/presentation/transfer_form.dart`, `test/features/transaction/transfer_form_test.dart`
- Modify: transaction form, view, detail, tile, view model, `lib/app/router/routes.dart`, `lib/app/router/app_router.dart`, `lib/features/account/presentation/account_types.dart`

- [ ] **Step 1: Write failing widget tests**

Saving a transfer moves both balances. Save stays disabled for the same account. Transfer tiles and details render without a category. Editing a refund keeps it a refund.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/transaction/transfer_form_test.dart`

- [ ] **Step 3: Build the screens**

The new transaction page gets "Transfer between accounts" opening `Routes.transferForm` with amount, From, To, date and note. Editing a transfer opens that form. Show "From → To" with a neutral colour when there is no category. An expense detail page gets "Record refund", asking for the amount, reusing category and account, dated today. Filter becomes Expense, Income, Transfer and Refund. Add account type 9, "Wallet".

```dart
class TransferForm extends StatefulWidget {
  const TransferForm({super.key, this.transaction});
  final Transaction? transaction;
  // Amount, From, To, date, note. Save disabled when From == To or amount is empty.
}
```

- [ ] **Step 4: Run `flutter test`**

---

### Task 4: Record the wave 2 schema

Add under K-35 in `backlog.md` and tick it after Task 10:

- `recurring_items`: account, category, amount, schedule, next due. Later, a nullable `transactions.recurring_item_id`.
- `loans` and `cards`: one row per account, keyed by `account_id`. EMIs and bill payments are transfers plus an interest expense.
- `holdings`: belongs to an investment account. Buying is a transfer into that account.

No empty tables are created now.
