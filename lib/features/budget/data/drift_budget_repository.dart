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

  Selectable<Budget> _templates(String userId) => (_db.select(_db.budgets)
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
      (_db.update(_db.categoryBudgets)..where(
        (t) => t.id.equals(id),
      )).write(values.copyWith(updatedAt: Value(DateTime.now())));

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
  Future<List<CategoryWiseBudget>> previousCategories(
    String templateId, {
    required DateTime before,
  }) async {
    final row =
        await (_db.select(_db.userBudgets)
              ..where(
                (t) =>
                    t.budgetId.equals(templateId) &
                    t.endDate.isSmallerThanValue(_day.toSql(before)) &
                    t.deletedAt.isNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.endDate)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? [] : _categories(row.id);
  }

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
