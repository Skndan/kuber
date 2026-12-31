---
name: K-05 Drift database
overview: Replace Isar with Drift (SQLite) using UUID ids, integer paise and sync columns, with no data import. Also update freeRASP, which fails the 16 KB rule on its own, and add a CI check covering every 64-bit library in the bundle.
todos:
  - id: money-ids
    content: "Task 1: Add Money, MoneyInputFormatter and newId with tests"
    status: in_progress
  - id: drift-schema
    content: "Task 2: Add Drift dependencies, tables, converters and AppDatabase beside Isar"
    status: pending
  - id: cutover
    content: "Task 3: Move models, repositories, session, use cases, ViewModels, views and tests to Drift"
    status: pending
  - id: remove-isar
    content: "Task 4: Remove Isar packages and Gradle workaround, tighten the layering test, update README"
    status: pending
  - id: page-size
    content: "Task 5: Update freeRASP, add the 16 KB check script and CI step, verify the prod bundle"
    status: pending
  - id: final-check
    content: "Task 6: Run the full gate, check on a device, tick K-05"
    status: pending
isProject: false
---

# K-05 Replace Isar with Drift Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Store all local data in SQLite through Drift, remove Isar, and ship a bundle whose 64-bit native libraries are all 16 KB aligned.

**Architecture:** `AppDatabase` owns the tables. Mappers turn its rows into the existing model classes, which become plain Dart without Isar. Repository interfaces keep their shape, with `String` ids and `Money` amounts. Use cases still receive a `RunInTransaction`, now `AppDatabase.transaction`.

**Tech Stack:** Flutter 3.44, Drift 2.34, sqlite3 3.x (prebuilt through build hooks), provider, Python 3 `unittest` for the CI script.

## Read this first

- **No import.** You confirmed there are no real installs. Test devices start with an empty database and go through onboarding again.
- **freeRASP must be updated too.** 7.1.0 is locked today and 16 KB support arrived in 7.2.0. Task 5 pins 7.2.2, the smallest safe step. Newer versions add location and Wi-Fi checks you may not want.
- **The next release becomes 2.0.0.** Your commit rules require `!` for a database contract change, and `release.py` turns that into a major bump. The backlog calls the release v1.0.
- **Baseline:** 58 of 98 tests fail on this Windows machine today, because the test helper loads the Linux Isar library and the layering test splits paths on `/`. All tests should pass here after Task 4.
- **Not yet proven:** the dependency versions match by their published constraints, but I have not run `pub get`. If Task 2 Step 1 cannot resolve, stop and report the conflict.
- **My time:** roughly 30-45 minutes, mostly test runs and one release build. I have not timed that build.

Editing forms also gets fixed, because these lines change anyway:

- Amounts preload as "1000.0" into a digits-only field, so an edit can turn 1000 into 10000.
- The account number is lost on edit.
- The budget alert loads 50 into a 0-1 slider.
- A zero budget crashes the percentage.

Left for K-06: the stored `spent` total, `getBetween` excluding its bounds (budget totals can miss first-day and last-day expenses), and `transactionType` never being set to credit.

## Global Constraints

- UUID ids, money as integer paise, `updated_at`, `deleted_at` on every table.
- No Isar package, generated file or Gradle workaround remains.
- `domain/` never imports Flutter, Drift or `data/`. `presentation/` never imports Drift or the database files.
- Do not use `drift_flutter`; it pulls in end-of-life SQLite packages.
- Commits follow Conventional Commits 1.0.0. Stage files by path.
- Never stage the existing edits in `backlog.md` or `env/example.json` with this work.
- Run commands from the repo root in bash.

## File Structure

Create:

- `lib/core/money/money.dart`: the `Money` type and parsing
- `lib/core/money/money_input_formatter.dart`: shared amount input rule
- `lib/core/ids/new_id.dart`: UUIDv7 ids
- `lib/product/db/tables.dart`, `converters.dart`, `mappers.dart`, `app_database.dart` and the generated `app_database.g.dart`
- `.github/scripts/check_page_size.py` and `test_check_page_size.py`

Replace: five `isar_*_repository.dart` files become `drift_*_repository.dart`.

Delete: `lib/product/db/db.dart`, `lib/product/db/schema/*.g.dart`, and the empty `notification`, `record` and `recurring` schema files.

---

### Task 1: Money and ids

**Files:**
- Create: `lib/core/money/money.dart`, `lib/core/money/money_input_formatter.dart`, `lib/core/ids/new_id.dart`
- Modify: `lib/core/extensions/string_extension.dart`
- Test: `test/core/money/money_test.dart`

**Interfaces:**
- Produces: `Money(int paise)`, `Money.rupees(int)`, `Money.zero`, `Money.parse(String)`, `Money.tryParse(String)`, operators `+ - unary- * ~/ < >`, `double rupees`, `String toInput`, `double ratioOf(Money total)`, `String toAmount`, `String toWholeAmount`, `MoneyInputFormatter({bool allowNegative})`, `String newId()`.

- [ ] **Step 1: Create the branch and save this plan**

```bash
git switch -c feat/k-05-drift
```

Copy this plan to `docs/superpowers/plans/2026-12-30-drift-database.md`, then:

```bash
git add docs/superpowers/plans/2026-12-30-drift-database.md
git commit -m "docs: add Drift database plan"
```

- [ ] **Step 2: Write the failing test** in `test/core/money/money_test.dart`

```dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';

void main() {
  test('parses exact paise', () {
    expect(Money.parse('₹1,250.50'), const Money(125050));
    expect(Money.parse('0.1') + Money.parse('0.2'), const Money(30));
    expect(Money.parse('.5'), const Money(50));
    expect(Money.parse('5.'), const Money(500));
    expect(Money.parse('-20'), const Money(-2000));
  });

  test('rejects anything that is not an amount', () {
    for (final text in ['', '-', '.', 'abc', 'null', '1.234', '1.2.3']) {
      expect(Money.tryParse(text), isNull, reason: text);
      expect(() => Money.parse(text), throwsFormatException, reason: text);
    }
  });

  test('formats for display and for input', () {
    expect(const Money(125050).toAmount, '₹1,250.50');
    expect(const Money(-5).toAmount, '-₹0.05');
    expect(const Money(125050).toWholeAmount, '₹1,251');
    expect(const Money(20000).toInput, '200');
    expect(const Money(-20005).toInput, '-200.05');
  });

  test('ratio is safe when the total is zero', () {
    expect(const Money(50).ratioOf(const Money(200)), 0.25);
    expect(Money.zero.ratioOf(Money.zero), 0);
    expect(const Money(1).ratioOf(Money.zero), 1);
  });

  test('input allows two decimals and an optional minus', () {
    String type(String text, {bool allowNegative = false}) =>
        MoneyInputFormatter(allowNegative: allowNegative)
            .formatEditUpdate(
              const TextEditingValue(text: 'old'),
              TextEditingValue(text: text),
            )
            .text;
    expect(type('12.34'), '12.34');
    expect(type('12.345'), 'old');
    expect(type('-5'), 'old');
    expect(type('-5', allowNegative: true), '-5');
    expect(type('1234567890'), 'old');
  });

  test('ids are unique UUIDs', () {
    expect({for (var i = 0; i < 100; i++) newId()}, hasLength(100));
    expect(newId(), hasLength(36));
  });
}
```

- [ ] **Step 3: Run it.** `flutter test test/core/money/money_test.dart`. Expected: FAIL, the three imports do not exist.

- [ ] **Step 4: Implement**

`lib/core/money/money.dart`:

```dart
/// An amount in whole paise, so sums never pick up rounding errors.
extension type const Money(int paise) {
  const Money.rupees(int rupees) : this(rupees * 100);

  static const zero = Money(0);

  static final _pattern = RegExp(r'^(-?)(\d{0,12})(?:\.(\d{0,2}))?$');

  /// Accepts text such as "₹1,250.50". Throws [FormatException] otherwise.
  static Money parse(String text) =>
      tryParse(text) ?? (throw FormatException('Invalid amount', text));

  static Money? tryParse(String text) {
    final match = _pattern.firstMatch(text.replaceAll(RegExp(r'[₹,\s]'), ''));
    if (match == null) return null;
    final whole = match[2]!;
    final fraction = match[3] ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    final paise =
        (int.tryParse(whole) ?? 0) * 100 + int.parse(fraction.padRight(2, '0'));
    return Money(match[1] == '-' ? -paise : paise);
  }

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator -() => Money(-paise);
  Money operator *(int factor) => Money(paise * factor);
  Money operator ~/(int divisor) => Money(paise ~/ divisor);
  bool operator <(Money other) => paise < other.paise;
  bool operator >(Money other) => paise > other.paise;

  /// For widgets that need a number. Never calculate with this.
  double get rupees => paise / 100;

  /// Plain text for an input field, such as "200" or "200.50".
  String get toInput {
    final text = paise.abs().toString().padLeft(3, '0');
    final split = text.length - 2;
    final fraction = text.substring(split);
    return '${paise < 0 ? '-' : ''}${text.substring(0, split)}'
        '${fraction == '00' ? '' : '.$fraction'}';
  }

  /// The share of [total]. With no total, any spending counts as all of it.
  double ratioOf(Money total) =>
      total.paise == 0 ? (paise > 0 ? 1 : 0) : paise / total.paise;
}
```

`lib/core/money/money_input_formatter.dart`:

```dart
import 'package:flutter/services.dart';

/// Allows up to nine rupee digits and two decimals.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({bool allowNegative = false})
    : _pattern = RegExp(
        '^${allowNegative ? '-?' : ''}\\d{0,9}(\\.\\d{0,2})?\$',
      );

  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _pattern.hasMatch(newValue.text) ? newValue : oldValue;
}
```

`lib/core/ids/new_id.dart`:

```dart
import 'package:uuid/uuid.dart';

/// A UUIDv7. Time-ordered, and safe to create offline on several devices.
String newId() => const Uuid().v7();
```

In `string_extension.dart`, import `package:kuber/core/money/money.dart` and add before `IndianCurrencyFormat3`:

```dart
extension MoneyFormat on Money {
  /// Two decimals, such as "₹1,250.50".
  String get toAmount =>
      '${paise < 0 ? '-' : ''}${(paise.abs() ~/ 100).toAmount}'
      '.${(paise.abs() % 100).toString().padLeft(2, '0')}';

  /// Rounded to the rupee, such as "₹1,251".
  String get toWholeAmount => (paise / 100).round().toAmount;
}
```

- [ ] **Step 5: Run it again.** Same command. Expected: PASS, 6 tests.

- [ ] **Step 6: Commit**

```bash
git add lib/core/money lib/core/ids lib/core/extensions/string_extension.dart test/core/money
git commit -m "refactor(money): add integer paise amounts and UUID ids"
```

---

### Task 2: Drift database beside Isar

**Files:**
- Modify: `pubspec.yaml`, `pubspec.lock`
- Create: `lib/product/db/converters.dart`, `tables.dart`, `app_database.dart`, `app_database.g.dart`
- Test: `test/product/db/app_database_test.dart`

**Interfaces:**
- Consumes: `Money`, `newId()`.
- Produces: `AppDatabase(QueryExecutor)`, `AppDatabase.file(File)`, `static Future<AppDatabase> AppDatabase.open()`, `Future<void> clear()`, the inherited `transaction`, and the row and companion classes for seven tables.

- [ ] **Step 1: Change dependencies.** In `pubspec.yaml`, remove `isar_generator` and `mockito` (both pin old analyzers and `mockito` is unused). Under `# Database` add `drift: ^2.34.3`. Under `dev_dependencies` set `build_runner: ^2.15.1` and add `drift_dev: ^2.34.5`.

Run: `flutter pub get`. Expected: resolves, with `isar` still present.

- [ ] **Step 2: Write the failing test** in `test/product/db/app_database_test.dart`

```dart
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/app_database.dart';

void main() {
  final created = DateTime(2026, 1, 2, 3, 4, 5, 6, 7);

  AppDatabase memory() {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<void> addUser(AppDatabase db) => db
      .into(db.users)
      .insert(
        UsersCompanion.insert(
          id: 'u1',
          createdAt: created,
          updatedAt: created,
          dashboardWidgets: const Value(['a', 'b']),
        ),
      );

  Future<void> addAccount(AppDatabase db, {String userId = 'u1'}) => db
      .into(db.accounts)
      .insert(
        AccountsCompanion.insert(
          id: 'a1',
          userId: userId,
          balance: const Money(1050),
          createdAt: created,
          updatedAt: created,
        ),
      );

  test('stores money, lists and microseconds exactly', () async {
    final db = memory();
    await addUser(db);
    await addAccount(db);
    final user = await db.select(db.users).getSingle();
    final account = await db.select(db.accounts).getSingle();
    expect(user.dashboardWidgets, ['a', 'b']);
    expect(user.createdAt, created);
    expect(user.deletedAt, isNull);
    expect(account.balance, const Money(1050));
  });

  test('rejects a row that points at a missing user', () async {
    final db = memory();
    await expectLater(addAccount(db, userId: 'nobody'), throwsException);
  });

  test('a failure rolls back nested transactions', () async {
    final db = memory();
    await expectLater(
      db.transaction(() async {
        await db.transaction(() => addUser(db));
        throw Exception('boom');
      }),
      throwsException,
    );
    expect(await db.select(db.users).get(), isEmpty);
  });

  test('clear removes linked rows', () async {
    final db = memory();
    await addUser(db);
    await addAccount(db);
    await db.clear();
    expect(await db.select(db.users).get(), isEmpty);
    expect(await db.select(db.accounts).get(), isEmpty);
  });

  test('data survives closing and reopening the file', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/kuber.sqlite');
    final first = AppDatabase.file(file);
    await addUser(first);
    await first.close();
    final second = AppDatabase.file(file);
    expect((await second.select(second.users).getSingle()).id, 'u1');
    await second.close();
  });
}
```

- [ ] **Step 3: Run it.** `flutter test test/product/db/app_database_test.dart`. Expected: FAIL, `app_database.dart` does not exist.

- [ ] **Step 4: Implement**

`lib/product/db/converters.dart`:

```dart
import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores an instant in microseconds. Drift's default keeps whole seconds.
class InstantConverter extends TypeConverter<DateTime, int> {
  const InstantConverter();

  @override
  DateTime fromSql(int fromDb) => DateTime.fromMicrosecondsSinceEpoch(fromDb);

  @override
  int toSql(DateTime value) => value.microsecondsSinceEpoch;
}

/// Stores a calendar day as YYYY-MM-DD, so time zones cannot shift it.
class DayConverter extends TypeConverter<DateTime, String> {
  const DayConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) => value.toIso8601String().substring(0, 10);
}

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
```

`lib/product/db/tables.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// Columns every synced table needs. Rows with [deletedAt] are hidden.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const InstantConverter())();
  IntColumn get updatedAt => integer().map(const InstantConverter())();
  IntColumn get deletedAt =>
      integer().map(const InstantConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UserRow')
@TableIndex(name: 'users_device', columns: {#deviceId})
class Users extends Table with SyncColumns {
  TextColumn get suid => text().nullable()();
  TextColumn get email => text().nullable().unique()();
  TextColumn get name => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get authProvider => text().nullable()();
  TextColumn get personaType => text().nullable()();
  TextColumn get dashboardWidgets =>
      text().map(const StringListConverter()).nullable()();
  TextColumn get bottomNavMenus =>
      text().map(const StringListConverter()).nullable()();
  TextColumn get overflowMenus =>
      text().map(const StringListConverter()).nullable()();
  BoolColumn get isAnonymous => boolean().withDefault(const Constant(true))();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
}

@DataClassName('AccountRow')
@TableIndex(name: 'accounts_user', columns: {#userId})
class Accounts extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get name => text().nullable()();
  TextColumn get accountNumber => text().nullable()();
  IntColumn get balance =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  IntColumn get typeId => integer().nullable()();
  TextColumn get typeIcon => text().nullable()();
  TextColumn get typeName => text().nullable()();
}

@DataClassName('CategoryRow')
@TableIndex(name: 'categories_user', columns: {#userId})
class Categories extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  TextColumn get type => textEnum<CategoryType>().nullable()();
}

@DataClassName('BudgetRow')
@TableIndex(name: 'budgets_user', columns: {#userId})
class Budgets extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get title => text()();
  IntColumn get planned =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  TextColumn get period => text()();
  IntColumn get alert => integer()();
}

@DataClassName('UserBudgetRow')
@TableIndex(name: 'user_budgets_user_start', columns: {#userId, #startDate})
class UserBudgets extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get budgetId => text().references(Budgets, #id)();
  IntColumn get planned =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  IntColumn get spent =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  TextColumn get startDate => text().map(const DayConverter())();
  TextColumn get endDate => text().map(const DayConverter())();
}

@DataClassName('CategoryBudgetRow')
@TableIndex(name: 'category_budgets_budget', columns: {#userBudgetId})
class CategoryBudgets extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get userBudgetId => text().references(UserBudgets, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get planned =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  IntColumn get spent =>
      integer().map(TypeConverter.extensionType<Money, int>())();
}

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_user_created', columns: {#userId, #createdAt})
class Transactions extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  IntColumn get amount =>
      integer().map(TypeConverter.extensionType<Money, int>())();
  TextColumn get description => text().nullable()();
  TextColumn get tagIds => text().map(const StringListConverter())();
  TextColumn get paymentMode => text().nullable()();
  TextColumn get bank => text().nullable()();
  TextColumn get merchant => text().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get source => text()();
  TextColumn get transactionType => text()();
  BoolColumn get isAiCategorized =>
      boolean().withDefault(const Constant(false))();
}
```

`lib/product/db/app_database.dart`:

```dart
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Accounts,
    Categories,
    Budgets,
    UserBudgets,
    CategoryBudgets,
    Transactions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Runs queries on a background isolate.
  AppDatabase.file(File file) : super(NativeDatabase.createInBackground(file));

  static Future<AppDatabase> open() async {
    final dir = await getApplicationSupportDirectory();
    return AppDatabase.file(File(p.join(dir.path, 'kuber.sqlite')));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Permanently deletes every stored record.
  Future<void> clear() => transaction(() async {
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
```

- [ ] **Step 5: Generate, then keep the Isar files.** build_runner owns every `.g.dart` name and may delete the old Isar ones, which are still needed until Task 3.

```bash
dart run build_runner build
git restore -- lib/product/db/schema
```

Expected: `lib/product/db/app_database.g.dart` exists and `git status --short lib/product/db/schema` prints nothing.

- [ ] **Step 6: Run the test.** Same command as Step 3. Expected: PASS, 5 tests.

- [ ] **Step 7: Commit**

```bash
git add pubspec.yaml pubspec.lock lib/product/db/converters.dart lib/product/db/tables.dart lib/product/db/app_database.dart lib/product/db/app_database.g.dart test/product/db/app_database_test.dart
git commit -m "build(database): add Drift schema with sync columns"
```

---

### Task 3: Move the app to Drift

One large task, because ids, amounts and linked models change type together. The project does not compile between Steps 2 and 7.

**Files:**
- Rewrite: seven files in `lib/product/db/schema/`, five repositories, `test/support/{test_database,fixture}.dart`
- Create: `lib/product/db/mappers.dart`
- Modify: domain, ViewModels, views, DI, `lib/main.dart`, `lib/app/app.dart`, `lib/core/enums/pref.dart`, tests
- Delete: `lib/product/db/db.dart`, `lib/product/db/schema/*.g.dart`, three empty schema files, `test/product/db/database_service_test.dart`

**Interfaces:**
- Consumes: everything from Tasks 1 and 2.
- Produces: models with `String id`; `Transaction.account`, `.category`, `.userId`; `DriftUserRepository`, `DriftAccountRepository`, `DriftCategoryRepository`, `DriftBudgetRepository`, `DriftTransactionRepository`, each taking `AppDatabase`; `MarkApp({required AppDatabase database})`.

- [ ] **Step 1: Update the test support and tests first**

`test/support/test_database.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/db/app_database.dart';

/// Opens an in-memory database that closes after the current test.
AppDatabase openTestDatabase() {
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return db;
}
```

In `test/support/fixture.dart`:

- Replace the five `isar_` repository imports and class names with `drift_` and `Drift`. Replace the `db.dart` import with `app_database.dart`. Add imports for `package:drift/drift.dart` with `show Table, TableInfo`, `package:kuber/core/money/money.dart` and `package:kuber/product/db/mappers.dart`.
- Use `final db = openTestDatabase();`, `final AppDatabase db;`, `final String userId;`, and `db.transaction` for every `db.write` passed as `runInTransaction`.
- Add above the class: `Money rs(int rupees) => Money.rupees(rupees);`
- Change the amount parameters to whole rupees: `addAccount({int balance = 1000})` sets `..balance = rs(balance)`. `addBudget({int planned = 1000, ...})` uses `rs(planned)` in all three places and `spent: Money.zero`.
- Replace `addRawTransaction` and add three helpers:

```dart
  Future<Transaction> addRawTransaction(
    Category category,
    int amount, {
    DateTime? at,
  }) async {
    final tx =
        Transaction()
          ..amount = rs(amount)
          ..createdAt = at ?? midMonth
          ..userId = userId
          ..category = category;
    await db.into(db.transactions).insert(tx.toRow());
    return tx;
  }

  Future<Account> account(String id) async =>
      (await accounts.getAll(userId)).firstWhere((a) => a.id == id);

  Future<Category> category(String id) async =>
      (await categories.getAll(userId)).firstWhere((c) => c.id == id);

  Future<int> count(TableInfo<Table, dynamic> table) async =>
      (await db.select(table).get()).length;
```

Apply these test edits:

- `account_test.dart`: `..balance = rs(100)`; `getAll('missing')`; `adjustBalance(account.id, rs(-30))`; `(await f.account(account.id)).balance` equals `rs(70)`; `adjustBalance('missing', rs(1))`; `existing: await f.account(account.id)`; saved balance `rs(250)`. In the edit test add `'accountNumber': '1234'` to the form and expect `saved.accountNumber` to be `'1234'`.
- `category_viewmodel_test.dart`: `existing: await f.category(category.id)`.
- `category_repository_test.dart`: before saving "Other", add `final otherUser = await f.users.save(User()..deviceId = 'other');`, import `user.schema.dart`, and use `userId: otherUser`.
- `session_test.dart`: after clear, `userId` is `''`; use `await f.count(f.db.users)`. Add:

```dart
  test('a login flag without a user id does not count as signed in', () async {
    await f.session.clear();
    await f.session.markLoggedIn();
    expect(f.session.isLoggedIn, isFalse);
  });
```

- `profile_test.dart`: `await f.count(f.db.accounts)`.
- `home_test.dart`: `setSpent(budget.id, rs(400))`; expect `rs(1000)`, `rs(600)`, `rs(100)`, `rs(120)`, and `rs(1000)` for `model.summary!.planned`.
- `budget_test.dart`: `limit(Category c, [int amount = 500])` with `budget: rs(amount)`; wrap each `amount:`, `..planned =`, `setSpent` value and each expected `spent`, `planned`, `budget` and `updateSpent` number in `rs(...)`. Keep form strings as text. Add:

```dart
  test('removing a category keeps a deleted row for sync', () async {
    final rent = await f.addCategory();
    final id = (await f.addBudget(tracked: [rent])).userBudget.id;
    await f.budgets.removeCategory(id, rent.id);
    final row = await f.db.select(f.db.categoryBudgets).getSingle();
    expect(row.deletedAt, isNotNull);
  });
```

- `transaction_draft_test.dart`: ids `'acc'` and `'cat'`; amount `const Money(125050)`; import `money.dart`.
- `transaction_repository_test.dart`: `draft(String account, int amount)` with `amount: rs(amount)`; `f.db.transaction(...)`; `loaded!.account!.id`, `loaded.category!.id`, `loaded.userId`; `updated.amount` equals `rs(150)`; pass `day` instead of `day.toDouble()`; recent amounts equal `[6, 5, 4, 3, 2].map(rs)`.
- `transaction_use_cases_test.dart`: ids are `String`; delete the two "burn id 1" lines and their comment; `draft` takes `required int amount` and passes `rs(amount)`; `seedTransaction` takes `int` and returns `Future<String>`. Wrap expected balances, spends and `balanceDelta` amounts in `rs(...)`, with `Money.zero` for the null type. Use `account: 'missing'` and `f.count(f.db.transactions)`. Replace the two helpers:

```dart
  Future<Money> balance([String? id]) async =>
      (await f.account(id ?? accountId)).balance;
  Future<Money> spent() async => (await f.activeBudget()).userBudget.spent;
```

  Also delete `userBudgetId`, keeping the `await f.addBudget(...)` call.
- `transaction_form_test.dart`: `amount: rs(200)` and expect `'₹200'`.
- Delete `test/product/db/database_service_test.dart`. Task 2 covers its cases.

Run: `flutter test test/features`. Expected: FAIL to compile, because the Drift repositories do not exist.

- [ ] **Step 2: Replace the models**

`user.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';

class User {
  String id = newId();
  String? suid;
  String? email;
  String? name;
  String? avatarUrl;
  String? currency;
  String? deviceId;
  String? authProvider;
  String? personaType;
  List<String>? dashboardWidgets;
  List<String>? bottomNavMenus;
  List<String>? overflowMenus;
  bool isAnonymous = true;
  bool isPaid = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
```

`account.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class Account {
  String id = newId();
  String? name;
  String? accountNumber;
  Money balance = Money.zero;
  AccountType? accountType;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}

class AccountType {
  int? id;
  String? icon;
  String? name;
}
```

`category.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';

class Category {
  String id = newId();
  String name = '';
  String icon = '';
  int color = 0;
  CategoryType? type;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}

/// Stored by name, so renaming a value needs a migration.
enum CategoryType { credit, debit, savings, investment, debt }
```

`budget.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class Budget {
  String id = newId();
  String title = '';
  Money planned = Money.zero;
  String period = 'monthly';
  int alert = 50;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
```

`userBudget.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class UserBudget {
  String id = newId();
  Money planned = Money.zero;
  Money spent = Money.zero;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
```

`categoryBudget.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class CategoryBudget {
  String id = newId();
  String categoryId = '';
  Money planned = Money.zero;
  Money spent = Money.zero;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
```

`transaction.schema.dart`:

```dart
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

import 'account.schema.dart';
import 'category.schema.dart';

class Transaction {
  String id = newId();
  String userId = '';
  Account? account;
  Category? category;
  Money amount = Money.zero;
  String? description;
  List<String> tagIds = [];
  String? paymentMode;
  String? bank;
  String? merchant;
  String? location;
  String source = 'manual';
  String transactionType = 'debit';
  bool isAiCategorized = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
```

```bash
git rm lib/product/db/db.dart lib/product/db/schema/*.g.dart lib/product/db/schema/{notification,record,recurring}.schema.dart test/product/db/database_service_test.dart
```

- [ ] **Step 3: Add `lib/product/db/mappers.dart`**

```dart
import 'package:drift/drift.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/categoryBudget.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';

// Every toRow() stamps updatedAt, so no caller has to remember it.

extension UserRowMapper on UserRow {
  User toModel() =>
      User()
        ..id = id
        ..suid = suid
        ..email = email
        ..name = name
        ..avatarUrl = avatarUrl
        ..currency = currency
        ..deviceId = deviceId
        ..authProvider = authProvider
        ..personaType = personaType
        ..dashboardWidgets = dashboardWidgets
        ..bottomNavMenus = bottomNavMenus
        ..overflowMenus = overflowMenus
        ..isAnonymous = isAnonymous
        ..isPaid = isPaid
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension UserMapper on User {
  UsersCompanion toRow() => UsersCompanion(
    id: Value(id),
    suid: Value(suid),
    email: Value(email),
    name: Value(name),
    avatarUrl: Value(avatarUrl),
    currency: Value(currency),
    deviceId: Value(deviceId),
    authProvider: Value(authProvider),
    personaType: Value(personaType),
    dashboardWidgets: Value(dashboardWidgets),
    bottomNavMenus: Value(bottomNavMenus),
    overflowMenus: Value(overflowMenus),
    isAnonymous: Value(isAnonymous),
    isPaid: Value(isPaid),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension AccountRowMapper on AccountRow {
  Account toModel() =>
      Account()
        ..id = id
        ..name = name
        ..accountNumber = accountNumber
        ..balance = balance
        ..accountType =
            (AccountType()
              ..id = typeId
              ..icon = typeIcon
              ..name = typeName)
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension AccountMapper on Account {
  AccountsCompanion toRow(String userId) => AccountsCompanion(
    id: Value(id),
    userId: Value(userId),
    name: Value(name),
    accountNumber: Value(accountNumber),
    balance: Value(balance),
    typeId: Value(accountType?.id),
    typeIcon: Value(accountType?.icon),
    typeName: Value(accountType?.name),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension CategoryRowMapper on CategoryRow {
  Category toModel() =>
      Category()
        ..id = id
        ..name = name
        ..icon = icon
        ..color = color
        ..type = type
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension CategoryMapper on Category {
  CategoriesCompanion toRow(String userId) => CategoriesCompanion(
    id: Value(id),
    userId: Value(userId),
    name: Value(name),
    icon: Value(icon),
    color: Value(color),
    type: Value(type),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension BudgetRowMapper on BudgetRow {
  Budget toModel() =>
      Budget()
        ..id = id
        ..title = title
        ..planned = planned
        ..period = period
        ..alert = alert
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension BudgetMapper on Budget {
  BudgetsCompanion toRow(String userId) => BudgetsCompanion(
    id: Value(id),
    userId: Value(userId),
    title: Value(title),
    planned: Value(planned),
    period: Value(period),
    alert: Value(alert),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension UserBudgetRowMapper on UserBudgetRow {
  UserBudget toModel() =>
      UserBudget()
        ..id = id
        ..planned = planned
        ..spent = spent
        ..startDate = startDate
        ..endDate = endDate
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension UserBudgetMapper on UserBudget {
  UserBudgetsCompanion toRow({
    required String userId,
    required String budgetId,
  }) => UserBudgetsCompanion(
    id: Value(id),
    userId: Value(userId),
    budgetId: Value(budgetId),
    planned: Value(planned),
    spent: Value(spent),
    startDate: Value(startDate),
    endDate: Value(endDate),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension CategoryBudgetRowMapper on CategoryBudgetRow {
  CategoryBudget toModel() =>
      CategoryBudget()
        ..id = id
        ..categoryId = categoryId
        ..planned = planned
        ..spent = spent
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension CategoryBudgetMapper on CategoryBudget {
  CategoryBudgetsCompanion toRow({
    required String userId,
    required String userBudgetId,
  }) => CategoryBudgetsCompanion(
    id: Value(id),
    userId: Value(userId),
    userBudgetId: Value(userBudgetId),
    categoryId: Value(categoryId),
    planned: Value(planned),
    spent: Value(spent),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension TransactionRowMapper on TransactionRow {
  Transaction toModel({AccountRow? account, CategoryRow? category}) =>
      Transaction()
        ..id = id
        ..userId = userId
        ..account = account?.toModel()
        ..category = category?.toModel()
        ..amount = amount
        ..description = description
        ..tagIds = tagIds
        ..paymentMode = paymentMode
        ..bank = bank
        ..merchant = merchant
        ..location = location
        ..source = source
        ..transactionType = transactionType
        ..isAiCategorized = isAiCategorized
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension TransactionMapper on Transaction {
  TransactionsCompanion toRow() => TransactionsCompanion(
    id: Value(id),
    userId: Value(userId),
    accountId: Value(account?.id),
    categoryId: Value(category?.id),
    amount: Value(amount),
    description: Value(description),
    tagIds: Value(tagIds),
    paymentMode: Value(paymentMode),
    bank: Value(bank),
    merchant: Value(merchant),
    location: Value(location),
    source: Value(source),
    transactionType: Value(transactionType),
    isAiCategorized: Value(isAiCategorized),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}
```

- [ ] **Step 4: Update the domain layer**

In every file under `lib/features/*/domain/`, change user, account, category, budget and transaction ids from `int` to `String`, and money from `double` to `Money`, importing `package:kuber/core/money/money.dart`. Leave `reminder_content.dart` alone; its int id is a notification id. The exact changes:

- `account_repository.dart`: `final String accountId`; all `String userId`; `adjustBalance(String accountId, Money delta)`.
- `category_repository.dart`: all `String userId`.
- `user_repository.dart`: `get(String id)`, `Future<String> save(User user)`.
- `session_repository.dart`: `String get userId`, `start({required String userId, ...})`.
- `start_session_use_case.dart`: `Future<String> call()`; delete `..updatedAt = now`.
- `budget_repository.dart`: `String` for `userId`, `budgetId`, `templateId`, `userBudgetId` and `categoryId`; `Future<String>` from `saveTemplate` and `savePeriodBudget`; `Money` for `amount` and `spent`.
- `budget_details.dart`: `final Money budget`, `required Money newBudget`.
- `transaction_repository.dart`: `final String transactionId`; `String` ids throughout.
- `apply_transaction_to_budgets_use_case.dart`: `String userId`, `String categoryId`, `Money amount`; the condition becomes `amount > Money.zero`.
- `save_budget_categories_use_case.dart`: `var spent = Money.zero;` and `tx.category?.id`.
- `save_budget_use_case.dart`: `var spent = Money.zero;` and `tx.category?.type`.
- `create_transactions_use_case.dart`: `tx.category?.type`.
- `get_budget_summary_use_case.dart`: four `Money` fields; `var spentToday = Money.zero;`; `tx.category?.type`; `dailyAverage: remaining ~/ daysRemaining`.

`balance_delta.dart`:

```dart
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// How a transaction of [type] changes its account balance.
Money balanceDelta(CategoryType? type, Money amount) => switch (type) {
  null => Money.zero,
  CategoryType.credit => amount,
  _ => -amount,
};
```

`update_transaction_use_case.dart`: `call(String id, ...)`, and:

```dart
  Future<void> _applyEffect(Transaction tx, int sign) async {
    final account = tx.account;
    final category = tx.category;
    if (account != null) {
      await _accounts.adjustBalance(
        account.id,
        balanceDelta(category?.type, tx.amount) * sign,
      );
    }
    if (category != null) {
      await _applyToBudgets(
        userId: _session.userId,
        categoryId: category.id,
        amount: tx.amount * sign,
        date: tx.createdAt,
      );
    }
  }
```

`transaction_draft.dart`: fields `String accountId`, `String categoryId`, `Money amount`, and:

```dart
    if (accountId is! String || categoryId is! String) {
      throw const FormatException('Account and category are required');
    }
    return TransactionDraft(
      accountId: accountId,
      categoryId: categoryId,
      amount: Money.parse(form['amount'].toString()),
      createdAt: _parseDate(form['createdAt']),
      description: form['description'] as String?,
      merchant: form['merchant'] as String?,
      paymentMode: form['paymentMode'] as String?,
    );
```

- [ ] **Step 5: Replace the repositories and session storage**

Rename first so history follows:

```bash
for f in account budget category transaction; do git mv lib/features/$f/data/isar_${f}_repository.dart lib/features/$f/data/drift_${f}_repository.dart; done
git mv lib/features/session/data/isar_user_repository.dart lib/features/session/data/drift_user_repository.dart
```

`drift_user_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db);

  final AppDatabase _db;

  @override
  Future<User?> get(String id) async =>
      (await (_db.select(_db.users)..where(
            (t) => t.id.equals(id) & t.deletedAt.isNull(),
          )).getSingleOrNull())
          ?.toModel();

  @override
  Future<User?> findByDeviceId(String deviceId) async =>
      (await (_db.select(_db.users)
                ..where(
                  (t) => t.deviceId.equals(deviceId) & t.deletedAt.isNull(),
                )
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.toModel();

  @override
  Future<String> save(User user) async {
    await _db.into(_db.users).insertOnConflictUpdate(user.toRow());
    return user.id;
  }
}
```

`drift_account_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  Selectable<Account> _forUser(String userId) =>
      (_db.select(_db.accounts)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .map((row) => row.toModel());

  @override
  Stream<List<Account>> watchAll(String userId) => _forUser(userId).watch();

  @override
  Future<List<Account>> getAll(String userId) => _forUser(userId).get();

  @override
  Future<void> save(Account account, {required String userId}) =>
      _db.into(_db.accounts).insertOnConflictUpdate(account.toRow(userId));

  @override
  Future<void> adjustBalance(String accountId, Money delta) =>
      _db.transaction(() async {
        final row =
            await (_db.select(_db.accounts)..where(
              (t) => t.id.equals(accountId) & t.deletedAt.isNull(),
            )).getSingleOrNull();
        if (row == null) throw AccountNotFoundException(accountId);
        await (_db.update(_db.accounts)
          ..where((t) => t.id.equals(accountId))).write(
          AccountsCompanion(
            balance: Value(row.balance + delta),
            updatedAt: Value(DateTime.now()),
          ),
        );
      });
}
```

`drift_category_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db);

  final AppDatabase _db;

  Selectable<Category> _forUser(String userId) =>
      (_db.select(_db.categories)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.name),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .map((row) => row.toModel());

  @override
  Stream<List<Category>> watchAll(String userId) => _forUser(userId).watch();

  @override
  Future<List<Category>> getAll(String userId) => _forUser(userId).get();

  @override
  Future<void> save(Category category, {required String userId}) =>
      saveAll([category], userId: userId);

  @override
  Future<void> saveAll(List<Category> categories, {required String userId}) =>
      _db.transaction(() async {
        for (final category in categories) {
          await _db
              .into(_db.categories)
              .insertOnConflictUpdate(category.toRow(userId));
        }
      });
}
```

`drift_budget_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/categoryBudget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final AppDatabase _db;

  static const _day = DayConverter();

  Selectable<Budget> _templates(String userId) =>
      (_db.select(_db.budgets)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .map((row) => row.toModel());

  Future<CategoryBudgetRow?> _limit(String userBudgetId, String categoryId) =>
      (_db.select(_db.categoryBudgets)
            ..where(
              (t) =>
                  t.userBudgetId.equals(userBudgetId) &
                  t.categoryId.equals(categoryId) &
                  t.deletedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<void> _updateLimit(String id, CategoryBudgetsCompanion values) =>
      (_db.update(_db.categoryBudgets)..where((t) => t.id.equals(id))).write(
        values.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> _changeSpent(
    String userBudgetId,
    Money Function(Money) change,
  ) async {
    final row =
        await (_db.select(_db.userBudgets)
          ..where((t) => t.id.equals(userBudgetId))).getSingleOrNull();
    if (row == null) return;
    await (_db.update(_db.userBudgets)
      ..where((t) => t.id.equals(userBudgetId))).write(
      UserBudgetsCompanion(
        spent: Value(change(row.spent)),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<CategoryWiseBudget>> _categories(String userBudgetId) async {
    final limits = _db.categoryBudgets;
    final rows =
        await (_db.select(limits).join([
                innerJoin(
                  _db.categories,
                  _db.categories.id.equalsExp(limits.categoryId),
                ),
              ])
              ..where(
                limits.userBudgetId.equals(userBudgetId) &
                    limits.deletedAt.isNull(),
              )
              ..orderBy([
                OrderingTerm(expression: limits.createdAt),
                OrderingTerm(expression: limits.id),
              ]))
            .get();
    return [
      for (final row in rows)
        CategoryWiseBudget(
          categoryBudget: row.readTable(limits).toModel(),
          category: row.readTable(_db.categories).toModel(),
        ),
    ];
  }

  @override
  Stream<List<Budget>> watchTemplates(String userId) =>
      _templates(userId).watch();

  @override
  Future<List<Budget>> getTemplates(String userId) => _templates(userId).get();

  @override
  Future<String> saveTemplate(Budget budget, {required String userId}) async {
    await _db.into(_db.budgets).insertOnConflictUpdate(budget.toRow(userId));
    return budget.id;
  }

  @override
  Future<List<BudgetDetails>> getActive(
    DateTime date, {
    required String userId,
  }) async {
    final day = _day.toSql(date);
    final periods = _db.userBudgets;
    final rows =
        await (_db.select(periods).join([
                innerJoin(
                  _db.budgets,
                  _db.budgets.id.equalsExp(periods.budgetId),
                ),
              ])
              ..where(
                periods.userId.equals(userId) &
                    periods.deletedAt.isNull() &
                    periods.startDate.isSmallerOrEqualValue(day) &
                    periods.endDate.isBiggerOrEqualValue(day),
              )
              ..orderBy([
                OrderingTerm(expression: periods.createdAt),
                OrderingTerm(expression: periods.id),
              ]))
            .get();
    return [
      for (final row in rows)
        BudgetDetails(
          userBudget: row.readTable(periods).toModel(),
          budget: row.readTable(_db.budgets).toModel(),
          categoryBudget: await _categories(row.readTable(periods).id),
        ),
    ];
  }

  @override
  Future<UserBudget?> findPeriodBudget(
    String budgetId, {
    required DateTime start,
    required DateTime end,
  }) async =>
      (await (_db.select(_db.userBudgets)
                ..where(
                  (t) =>
                      t.budgetId.equals(budgetId) &
                      t.startDate.equals(_day.toSql(start)) &
                      t.endDate.equals(_day.toSql(end)) &
                      t.deletedAt.isNull(),
                )
                ..limit(1))
              .getSingleOrNull())
          ?.toModel();

  @override
  Future<String> savePeriodBudget(
    UserBudget budget, {
    required String templateId,
    required String userId,
  }) async {
    await _db
        .into(_db.userBudgets)
        .insertOnConflictUpdate(
          budget.toRow(userId: userId, budgetId: templateId),
        );
    return budget.id;
  }

  @override
  Future<void> addSpend({
    required String userBudgetId,
    required String categoryId,
    required Money amount,
  }) => _db.transaction(() async {
    final limit = await _limit(userBudgetId, categoryId);
    if (limit == null) return;
    await _updateLimit(
      limit.id,
      CategoryBudgetsCompanion(spent: Value(limit.spent + amount)),
    );
    await _changeSpent(userBudgetId, (spent) => spent + amount);
  });

  @override
  Future<void> setSpent(String userBudgetId, Money spent) =>
      _db.transaction(() => _changeSpent(userBudgetId, (_) => spent));

  @override
  Future<void> saveCategory(
    String userBudgetId,
    CategoryBudgetData data, {
    required Money spent,
    required String userId,
  }) => _db.transaction(() async {
    final categoryId = data.categoryData.id;
    final existing = await _limit(userBudgetId, categoryId);
    if (existing != null) {
      await _updateLimit(
        existing.id,
        CategoryBudgetsCompanion(planned: Value(data.budget)),
      );
      return;
    }
    await _changeSpent(userBudgetId, (total) => total + spent);
    final limit =
        CategoryBudget()
          ..categoryId = categoryId
          ..planned = data.budget
          ..spent = spent;
    await _db
        .into(_db.categoryBudgets)
        .insert(limit.toRow(userId: userId, userBudgetId: userBudgetId));
  });

  @override
  Future<void> removeCategory(String userBudgetId, String categoryId) =>
      _db.transaction(() async {
        final limit = await _limit(userBudgetId, categoryId);
        if (limit == null) return;
        await _updateLimit(
          limit.id,
          CategoryBudgetsCompanion(deletedAt: Value(DateTime.now())),
        );
        await _changeSpent(userBudgetId, (total) => total - limit.spent);
      });
}
```

`drift_transaction_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  static const _instant = InstantConverter();

  /// Live transactions matching [filter], newest first, with links loaded.
  Selectable<Transaction> _query(Expression<bool> filter, {int? limit}) {
    final transactions = _db.transactions;
    final query =
        _db.select(transactions).join([
            leftOuterJoin(
              _db.accounts,
              _db.accounts.id.equalsExp(transactions.accountId),
            ),
            leftOuterJoin(
              _db.categories,
              _db.categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(filter & transactions.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.desc(transactions.createdAt),
            OrderingTerm.desc(transactions.id),
          ]);
    if (limit != null) query.limit(limit);
    return query.map(
      (row) => row
          .readTable(transactions)
          .toModel(
            account: row.readTableOrNull(_db.accounts),
            category: row.readTableOrNull(_db.categories),
          ),
    );
  }

  Expression<bool> _ofUser(String userId) =>
      _db.transactions.userId.equals(userId);

  Future<Transaction> _save(Transaction tx, TransactionDraft draft) async {
    final account =
        await (_db.select(_db.accounts)..where(
          (t) => t.id.equals(draft.accountId) & t.deletedAt.isNull(),
        )).getSingleOrNull();
    if (account == null) throw AccountNotFoundException(draft.accountId);
    final category =
        await (_db.select(_db.categories)..where(
          (t) => t.id.equals(draft.categoryId) & t.deletedAt.isNull(),
        )).getSingleOrNull();
    tx
      ..amount = draft.amount
      ..createdAt = draft.createdAt
      ..description = draft.description
      ..merchant = draft.merchant
      ..paymentMode = draft.paymentMode
      ..account = account.toModel()
      ..category = category?.toModel();
    await _db.into(_db.transactions).insertOnConflictUpdate(tx.toRow());
    return tx;
  }

  @override
  Stream<List<Transaction>> watchAll(String userId) =>
      _query(_ofUser(userId)).watch();

  @override
  Stream<List<Transaction>> watchRecent(String userId, {int limit = 5}) =>
      _query(_ofUser(userId), limit: limit).watch();

  @override
  Future<Transaction?> get(String id) =>
      _query(_db.transactions.id.equals(id)).getSingleOrNull();

  @override
  Future<List<Transaction>> getBetween(
    DateTime start,
    DateTime end, {
    required String userId,
  }) =>
      _query(
        _ofUser(userId) &
            _db.transactions.createdAt.isBiggerThanValue(
              _instant.toSql(start),
            ) &
            _db.transactions.createdAt.isSmallerThanValue(_instant.toSql(end)),
      ).get();

  @override
  Future<Transaction> create(
    TransactionDraft draft, {
    required String userId,
  }) => _db.transaction(() => _save(Transaction()..userId = userId, draft));

  @override
  Future<Transaction> update(String id, TransactionDraft draft) =>
      _db.transaction(() async {
        final tx = await get(id);
        if (tx == null) throw TransactionNotFoundException(id);
        return _save(tx, draft);
      });
}
```

In `lib/core/enums/pref.dart` replace `uid` with `userId`. A new key is needed because reading the old int as a string would throw on existing test devices. `prefs_session_repository.dart` becomes:

```dart
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

class PrefsSessionRepository implements SessionRepository {
  PrefsSessionRepository(this._prefs);

  final LocalManager _prefs;

  @override
  String get userId => _prefs.getString(Pref.userId);

  /// Devices from the Isar builds have the flag but no usable user id.
  @override
  bool get isLoggedIn => _prefs.getBool(Pref.isLoggedIn) && userId.isNotEmpty;

  @override
  Future<void> start({required String userId, required String suid}) async {
    await _prefs.setString(Pref.suid, suid);
    await _prefs.setString(Pref.userId, userId);
  }

  @override
  Future<void> markLoggedIn() => _prefs.setBool(Pref.isLoggedIn, true);

  @override
  Future<void> clear() async {
    await _prefs.setBool(Pref.isLoggedIn, false);
    await _prefs.setString(Pref.userId, '');
    await _prefs.setString(Pref.suid, '');
  }
}
```

- [ ] **Step 6: Wire it up**

- `app_providers.dart`: swap the `isar_`/`Isar` repository names for `drift_`/`Drift`, import `app_database.dart`, take `required AppDatabase database`, provide `Provider<AppDatabase>.value(value: database)`, and pass `database.transaction` wherever `database.write` was used. `clearDatabase: database.clear` stays.
- `app.dart`: `const MarkApp({super.key, required this.database});` with `final AppDatabase database;`, and pass `database: database`.
- `main.dart`: replace the init line with `final database = await AppDatabase.open();` and call `runApp(MarkApp(database: database));`.

- [ ] **Step 7: Update ViewModels and views.** Import `money.dart` where `Money` appears.

ViewModels:

- `account_viewmodel.dart`: `final String _userId;`; delete the `updatedAt` line; `..balance = Money.tryParse(form["balance"].toString()) ?? Money.zero`.
- `category_viewmodel.dart`: `final String _userId;`; delete the `updatedAt` line.
- `budget_viewmodel.dart`: `_toBudget` starts with `final budget = input.existing ?? Budget();` and no longer needs `now`; `..planned = Money.parse(input.form["planned"].toString())`.
- `budget_detail_viewmodel.dart`: `final spent = Money.parse(input.spent);` and `Command1<Money, ({String userBudgetId, String spent})>`.
- `splash_viewmodel.dart`: `Command0<String>`.
- `transaction_viewmodel.dart`: `String?` for `_selectedCategory` and its accessors; `String? _accountId;` with matching accessors. In `_initForm` use `"amount": '₹${transaction.amount.toInput}'`, `transaction.account?.id`, `transaction.category?.id`, `..add(transaction.category!)`, and:

```dart
    _accountId =
        transaction?.account?.id ?? _accountId ?? accountList.firstOrNull?.id;
```

Views:

- `account_widget.dart:61`: `account.balance.toAmount`.
- `account_form.dart`: spread `"name": widget.account!.name`, `"accountNumber": widget.account!.accountNumber`, `"balance": widget.account!.balance.toInput` instead of `toJson()`, keeping the `"type"` entry. The balance field uses `inputFormatters: [MoneyInputFormatter(allowNegative: true)]` and `keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true)`.
- `budget_form.dart`: initial value is `{'title': widget.budget!.title, 'period': widget.budget!.period, 'planned': widget.budget!.planned.toInput, 'alert': widget.budget!.alert / 100}`. The amount field uses `[MoneyInputFormatter()]` and `const TextInputType.numberWithOptions(decimal: true)`.
- `category_form.dart`:

```dart
  late final Map<String, dynamic>? initialValue = switch (widget.existing) {
    null => null,
    final c => {'name': c.name, 'icon': c.icon, 'color': c.color, 'type': c.type},
  };
```

- `category_sheet.dart`: `if (dd.budget > Money.zero) planned = dd.budget.toInput;`, `Money.tryParse(s) ?? Money.zero`, `budget: Money.zero`, and the same formatter and keyboard as the budget form.
- `budget_card.dart:38`: `var percent = (ub.spent.ratioOf(ub.planned) * 100).ceil();`
- `budget_category_tile.dart`: `var percentile = catBudget.spent.ratioOf(catBudget.planned) * 100;` and `"${catBudget.spent.toWholeAmount} of ${catBudget.planned.toWholeAmount}"`.
- `budget_detail_view.dart`: `var percent = (spent.ratioOf(total) * 100).ceilToDouble();`, `var allocatedBudget = Money.zero;`, every `.round().toAmount` and `.ceil().toAmount` on money becomes `.toWholeAmount`, and the spent field uses the same formatter and keyboard as the budget form.
- `card_widget.dart`: `model.summary!.remaining.rupees`, `.spentToday.rupees`, `.dailyAverage.rupees`.
- `transaction_form.dart`: `model.accountId = s;` in the radio, `"account": model.accountId,` in the form map, and a decimal keyboard on the amount.
- `transaction_view.dart`: `DropdownButtonFormField<String>` for the category, and `tx.category?.id` twice.
- `transaction_detail_view.dart` and `transaction_tile.dart`: `transaction.category` and `transaction.account` without `.value`.

In `string_extension.dart`, delete `IndianCurrencyFormat2` (on `double`) so an amount can no longer be formatted from a double.

- [ ] **Step 8: Verify**

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

Expected: no analyzer errors. Every test passes except possibly `layering_test.dart` on Windows, which Task 4 fixes.

- [ ] **Step 9: Commit**

```bash
git add lib test
git commit -m "refactor(database)!: replace Isar with Drift" -m "Ids are now UUIDs, amounts are integer paise, and every table has updated_at and deleted_at for sync." -m "BREAKING CHANGE: data stored by earlier builds is not imported"
```

---

### Task 4: Remove Isar

**Files:**
- Modify: `pubspec.yaml`, `pubspec.lock`, `android/build.gradle.kts:15-27`, `README.md`, `test/architecture/layering_test.dart`

**Interfaces:**
- Consumes: the Drift files from Tasks 2 and 3.
- Produces: a layering test that works on Windows and blocks Drift outside `data/`.

- [ ] **Step 1: Tighten the layering test.** Add this helper, then use `_path(file)` in place of every `file.path` in `_resolve`, `_violations` and the legacy test:

```dart
String _path(File file) => file.path.replaceAll(r'\', '/');

final _database = [
  RegExp('^package:drift/'),
  RegExp(r'product/db/(app_database|tables|converters|mappers)\.dart'),
];
```

In the presentation test, replace the `isar` and `db.dart` patterns with `..._database`. Add `..._database` to the domain test. Rename the domain test to `'domain depends on neither Flutter, the database nor outer layers'`. Change the legacy pattern to `RegExp(r'MaterialPageRoute|package:get_it/|package:isar/')`.

Run: `flutter test test/architecture`. Expected: PASS, 3 tests. To prove it bites, temporarily add `import 'package:drift/drift.dart';` to `balance_delta.dart`, see it FAIL, then undo.

- [ ] **Step 2: Remove the packages.** Delete `isar` and `isar_flutter_libs` from `pubspec.yaml`. Delete the `// isar_flutter_libs 3.1.0+1 predates AGP 8` comment and its `subprojects` block from `android/build.gradle.kts`. Run `flutter pub get`.

- [ ] **Step 3: Update `README.md`**

- "The Isar classes in `lib/product/db/schema` double as domain models." becomes "The plain classes in `lib/product/db/schema` are the domain models. `lib/product/db/mappers.dart` converts them to and from Drift rows."
- "Only this layer runs Isar or Supabase queries." becomes "Only this layer runs Drift or Supabase queries."
- "`DatabaseService.write`" becomes "`AppDatabase.transaction`".
- Add: "After changing `lib/product/db/tables.dart`, run `dart run build_runner build` and commit the generated file. Once a build has shipped, also raise `schemaVersion` and add a migration."

- [ ] **Step 4: Verify**

```bash
git grep -il isar -- ':!backlog.md' ':!CHANGELOG.md' ':!docs'
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

Expected: the first command lists only `test/architecture/layering_test.dart` and the comment in `prefs_session_repository.dart`. All tests pass, on Windows too.

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock android/build.gradle.kts README.md test/architecture/layering_test.dart
git commit -m "build(deps): remove Isar packages"
```

---

### Task 5: 16 KB alignment

**Files:**
- Create: `.github/scripts/check_page_size.py`, `.github/scripts/test_check_page_size.py`
- Modify: `.github/workflows/ci.yml`, `pubspec.yaml`, `pubspec.lock`

**Interfaces:**
- Produces: `python3 .github/scripts/check_page_size.py <bundle.aab>`, which exits 1 and names each bad library.

The check covers `arm64-v8a` and `x86_64`. The 16 KB rule applies to 64-bit devices only.

- [ ] **Step 1: Write the failing test** in `.github/scripts/test_check_page_size.py`

```python
import struct
import tempfile
import unittest
import zipfile
from pathlib import Path

import check_page_size


def elf(*alignments):
    """A minimal 64-bit ELF file with one PT_LOAD segment per alignment."""
    header = bytearray(64)
    header[:5] = b"\x7fELF\x02"
    struct.pack_into("<Q", header, 32, 64)
    struct.pack_into("<HH", header, 54, 56, len(alignments))
    segments = b"".join(struct.pack("<II6Q", 1, 0, 0, 0, 0, 0, 0, a) for a in alignments)
    return bytes(header) + segments


class CheckPageSizeTest(unittest.TestCase):
    def check(self, files):
        with tempfile.TemporaryDirectory() as tmp:
            bundle = Path(tmp) / "app.aab"
            with zipfile.ZipFile(bundle, "w") as archive:
                for name, data in files.items():
                    archive.writestr(name, data)
            return check_page_size.misaligned(bundle)

    def test_accepts_16_kb_and_larger(self):
        self.assertEqual(self.check({"base/lib/arm64-v8a/a.so": elf(0x4000, 0x10000)}), [])

    def test_reports_any_4_kb_segment(self):
        name = "base/lib/x86_64/a.so"
        self.assertEqual(self.check({name: elf(0x4000, 0x1000)}), [(name, 0x1000)])

    def test_ignores_32_bit_libraries(self):
        files = {"base/lib/armeabi-v7a/a.so": b"", "base/lib/arm64-v8a/a.so": elf(0x4000)}
        self.assertEqual(self.check(files), [])

    def test_fails_when_nothing_was_checked(self):
        with self.assertRaises(ValueError):
            self.check({"base/dex/classes.dex": b""})


if __name__ == "__main__":
    unittest.main()
```

Run: `python -m unittest discover -s .github/scripts`. Expected: ERROR, no module named `check_page_size`.

- [ ] **Step 2: Implement** `.github/scripts/check_page_size.py`

```python
"""Fail if a 64-bit native library in an app bundle is not 16 KB aligned."""

import struct
import sys
import zipfile

PAGE_SIZE = 0x4000
PT_LOAD = 1
ABIS = ("/lib/arm64-v8a/", "/lib/x86_64/")


def alignment(elf):
    """Return the smallest alignment of the segments loaded into memory."""
    if elf[:5] != b"\x7fELF\x02":
        raise ValueError("not a 64-bit ELF file")
    (offset,) = struct.unpack_from("<Q", elf, 32)
    size, count = struct.unpack_from("<HH", elf, 54)
    headers = [offset + i * size for i in range(count)]
    return min(
        struct.unpack_from("<Q", elf, h + 48)[0]
        for h in headers
        if struct.unpack_from("<I", elf, h)[0] == PT_LOAD
    )


def misaligned(bundle):
    with zipfile.ZipFile(bundle) as archive:
        names = [
            n for n in archive.namelist() if n.endswith(".so") and any(a in n for a in ABIS)
        ]
        if not names:
            raise ValueError("no 64-bit native libraries found")
        found = [(name, alignment(archive.read(name))) for name in names]
    return [(name, align) for name, align in found if align < PAGE_SIZE]


if __name__ == "__main__":
    bad = misaligned(sys.argv[1])
    for name, align in bad:
        print(f"{name}: aligned to {align // 1024} KB, needs 16 KB")
    if bad:
        sys.exit(1)
    print("All 64-bit native libraries are 16 KB aligned")
```

Run the Step 1 command again. Expected: OK.

- [ ] **Step 3: Update freeRASP.** Set `freerasp: 7.2.2` in `pubspec.yaml`, with the comment `# 7.2.0 added 16 KB page support. K-08 decides whether freeRASP stays.` Run `flutter pub get`.

- [ ] **Step 4: Build the real bundle and check it**

```bash
flutter build appbundle -t lib/main_prod.dart --flavor prod --dart-define-from-file=env/example.json --obfuscate --split-debug-info=build/symbols -P allowDebugSigning=true
python .github/scripts/check_page_size.py build/app/outputs/bundle/prodRelease/app-prod-release.aab
```

Expected: "All 64-bit native libraries are 16 KB aligned". If another library is listed, find its package, update it to the first release with 16 KB support, and repeat. Do not add an ignore list.

- [ ] **Step 5: Add the CI step** in `ci.yml`, directly after "Build prod app bundle with the debug key":

```yaml
      - name: Check 16 KB page alignment
        run: python3 .github/scripts/check_page_size.py build/app/outputs/bundle/prodRelease/app-prod-release.aab
```

- [ ] **Step 6: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "build(deps): update freerasp for 16 KB page support"
git add .github/scripts/check_page_size.py .github/scripts/test_check_page_size.py .github/workflows/ci.yml
git commit -m "ci: check native library page alignment"
```

---

### Task 6: Final check

**Files:**
- Modify: `backlog.md` (K-05 tick only, left uncommitted with your other ticks)

- [ ] **Step 1: Run the full gate**

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
python -m unittest discover -s .github/scripts
```

Expected: no analyzer errors and all tests pass.

- [ ] **Step 2: Check on a device.** `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`

1. Install over an older test build. The app opens at the start screen instead of crashing.
2. Finish onboarding, then add an account with balance 1000.50 and a budget of 5000 with one category.
3. Add an expense of 99.99 in that category. The balance shows ₹900.51 and the budget shows the spend.
4. Edit the account without changing anything. The balance and account number stay the same.
5. Force-stop and reopen. Everything is still there.
6. Delete local data. The app returns to the start screen with nothing left.

If no device is connected, report this step as not done.

- [ ] **Step 3: Tick K-05** in `backlog.md` once Steps 1 and 2 pass, then push the branch and confirm both CI jobs are green.

## Spec coverage

- Replace Isar with Drift: Tasks 2-4.
- Import old data: not needed, as you confirmed.
- UUID ids, integer paise, `updated_at`, `deleted_at`: Tasks 1-3.
- Isar is gone: Task 4 Step 4.
- Every library 16 KB aligned: Task 5, then enforced by CI.