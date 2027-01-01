import 'package:drift/drift.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/converters.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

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
}

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_user_created', columns: {#userId, #createdAt})
class Transactions extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  @ReferenceName('incomingTransfers')
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();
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
  TextColumn get transactionType =>
      textEnum<TransactionKind>().named('transaction_type')();
  BoolColumn get isAiCategorized =>
      boolean().withDefault(const Constant(false))();
}
