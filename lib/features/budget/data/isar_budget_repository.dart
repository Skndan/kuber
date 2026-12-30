import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:kuber/product/db/schema/categoryBudget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

class IsarBudgetRepository implements BudgetRepository {
  IsarBudgetRepository(this._db);

  final DatabaseService _db;

  QueryBuilder<Budget, Budget, QAfterFilterCondition> _templates(int userId) =>
      _db.budget.filter().user((q) => q.idEqualTo(userId));

  Future<CategoryBudget?> _categoryBudget(int userBudgetId, int categoryId) =>
      _db.categoryBudget
          .filter()
          .userBudget((q) => q.idEqualTo(userBudgetId))
          .category((q) => q.idEqualTo(categoryId))
          .findFirst();

  Future<void> _changeSpent(
    int userBudgetId,
    double Function(double) change,
  ) async {
    final budget = await _db.userBudget.get(userBudgetId);
    if (budget == null) return;
    budget.spent = change(budget.spent);
    await _db.userBudget.put(budget);
  }

  @override
  Stream<List<Budget>> watchTemplates(int userId) =>
      _templates(userId).watch(fireImmediately: true);

  @override
  Future<List<Budget>> getTemplates(int userId) => _templates(userId).findAll();

  @override
  Future<int> saveTemplate(Budget budget, {required int userId}) =>
      _db.write(() async {
        budget.user.value = await _db.user.get(userId);
        final id = await _db.budget.put(budget);
        await budget.user.save();
        return id;
      });

  @override
  Future<List<BudgetDetails>> getActive(
    DateTime date, {
    required int userId,
  }) async {
    final day = startOfDay(date);
    final rows =
        await _db.userBudget
            .filter()
            .user((q) => q.idEqualTo(userId))
            .startDateLessThan(day, include: true)
            .endDateGreaterThan(day, include: true)
            .findAll();

    final results = <BudgetDetails>[];
    for (final row in rows) {
      await row.budget.load();
      await row.user.load();
      final limits =
          await _db.categoryBudget
              .filter()
              .userBudget((q) => q.idEqualTo(row.id))
              .findAll();
      final categories = <CategoryWiseBudget>[];
      for (final limit in limits) {
        await limit.category.load();
        final category = limit.category.value;
        if (category != null) {
          categories.add(
            CategoryWiseBudget(categoryBudget: limit, category: category),
          );
        }
      }
      results.add(
        BudgetDetails(
          userBudget: row,
          budget: row.budget.value,
          categoryBudget: categories,
        ),
      );
    }
    return results;
  }

  @override
  Future<UserBudget?> findPeriodBudget(
    int budgetId, {
    required DateTime start,
    required DateTime end,
  }) =>
      _db.userBudget
          .filter()
          .budget((q) => q.idEqualTo(budgetId))
          .startDateEqualTo(start)
          .endDateEqualTo(end)
          .findFirst();

  @override
  Future<int> savePeriodBudget(
    UserBudget budget, {
    required int templateId,
    required int userId,
  }) => _db.write(() async {
    if (budget.id != Isar.autoIncrement) {
      return _db.isar.writeTxn(() => _db.userBudget.put(budget));
    }
    budget.user.value = await _db.user.get(userId);
    budget.budget.value = await _db.budget.get(templateId);
    final id = await _db.userBudget.put(budget);
    await budget.user.save();
    await budget.budget.save();
    return id;
  });

  @override
  Future<void> addSpend({
    required int userBudgetId,
    required int categoryId,
    required double amount,
  }) => _db.write(() async {
    final limit = await _categoryBudget(userBudgetId, categoryId);
    if (limit == null) return;
    limit.spent += amount;
    await _db.categoryBudget.put(limit);
    await _changeSpent(userBudgetId, (spent) => spent + amount);
  });

  @override
  Future<void> setSpent(int userBudgetId, double spent) =>
      _db.write(() => _changeSpent(userBudgetId, (_) => spent));

  @override
  Future<void> saveCategory(
    int userBudgetId,
    CategoryBudgetData data, {
    required double spent,
    required int userId,
  }) => _db.write(() async {
    final categoryId = data.categoryData.id;
    final existing = await _categoryBudget(userBudgetId, categoryId);
    if (existing != null) {
      existing.planned = data.budget;
      await _db.categoryBudget.put(existing);
      return;
    }

    await _changeSpent(userBudgetId, (total) => total + spent);
    final limit =
        CategoryBudget()
          ..user.value = await _db.user.get(userId)
          ..category.value = await _db.category.get(categoryId)
          ..userBudget.value = await _db.userBudget.get(userBudgetId)
          ..spent = spent
          ..planned = data.budget;
    await _db.categoryBudget.put(limit);
    await limit.user.save();
    await limit.category.save();
    await limit.userBudget.save();
  });

  @override
  Future<void> removeCategory(int userBudgetId, int categoryId) =>
      _db.write(() async {
        final limit = await _categoryBudget(userBudgetId, categoryId);
        if (limit == null) return;
        await _db.categoryBudget.delete(limit.id);
        await _changeSpent(userBudgetId, (total) => total - limit.spent);
      });
}
