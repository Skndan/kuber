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
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}

extension TransactionRowMapper on TransactionRow {
  Transaction toModel({
    AccountRow? account,
    AccountRow? toAccount,
    CategoryRow? category,
  }) =>
      Transaction()
        ..id = id
        ..userId = userId
        ..account = account?.toModel()
        ..toAccount = toAccount?.toModel()
        ..category = category?.toModel()
        ..amount = amount
        ..description = description
        ..tagIds = tagIds
        ..paymentMode = paymentMode
        ..bank = bank
        ..merchant = merchant
        ..location = location
        ..source = source
        ..kind = transactionType
        ..isAiCategorized = isAiCategorized
        ..createdAt = createdAt
        ..updatedAt = updatedAt;
}

extension TransactionMapper on Transaction {
  TransactionsCompanion toRow() => TransactionsCompanion(
    id: Value(id),
    userId: Value(userId),
    accountId: Value(account?.id),
    toAccountId: Value(toAccount?.id),
    categoryId: Value(category?.id),
    amount: Value(amount),
    description: Value(description),
    tagIds: Value(tagIds),
    paymentMode: Value(paymentMode),
    bank: Value(bank),
    merchant: Value(merchant),
    location: Value(location),
    source: Value(source),
    transactionType: Value(kind),
    isAiCategorized: Value(isAiCategorized),
    createdAt: Value(createdAt),
    updatedAt: Value(DateTime.now()),
  );
}
