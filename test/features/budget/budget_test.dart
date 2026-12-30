import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/budget_detail_viewmodel.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

CategoryBudgetData limit(Category c, [int amount = 500]) =>
    CategoryBudgetData(categoryData: c, budget: rs(amount));

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  group('repository', () {
    test('stores templates and finds the active period', () async {
      final details = await f.addBudget();
      final template = details.budget!;
      expect(await f.budgets.getTemplates(f.userId), hasLength(1));
      expect(await f.budgets.watchTemplates(f.userId).first, hasLength(1));
      final found = await f.budgets.findPeriodBudget(
        template.id,
        start: details.userBudget.startDate,
        end: details.userBudget.endDate,
      );
      expect(found!.id, details.userBudget.id);
      expect(
        await f.budgets.getActive(DateTime(2000), userId: f.userId),
        isEmpty,
      );
    });

    test('tracks spend only for budgeted categories', () async {
      final rent = await f.addCategory();
      final food = await f.addCategory(name: 'Food');
      final id = (await f.addBudget(tracked: [rent])).userBudget.id;

      await f.budgets.addSpend(
        userBudgetId: id,
        categoryId: rent.id,
        amount: rs(100),
      );
      await f.budgets.addSpend(
        userBudgetId: id,
        categoryId: food.id,
        amount: rs(50),
      );
      var details = await f.activeBudget();
      expect(details.userBudget.spent, rs(100));
      expect(details.categoryBudget!.single.categoryBudget.spent, rs(100));

      await f.budgets.removeCategory(id, rent.id);
      details = await f.activeBudget();
      expect(details.userBudget.spent, rs(0));
      expect(details.categoryBudget, isEmpty);

      await f.budgets.setSpent(id, rs(42));
      expect((await f.activeBudget()).userBudget.spent, rs(42));
    });

    test('removing a category keeps a deleted row for sync', () async {
      final rent = await f.addCategory();
      final id = (await f.addBudget(tracked: [rent])).userBudget.id;
      await f.budgets.removeCategory(id, rent.id);
      final row = await f.db.select(f.db.categoryBudgets).getSingle();
      expect(row.deletedAt, isNotNull);
    });
  });

  test('saving a budget counts spending already made this period', () async {
    await f.addRawTransaction(await f.addCategory(), 300);
    await f.addRawTransaction(
      await f.addCategory(name: 'Salary', type: CategoryType.credit),
      900,
    );
    await f.saveBudget(
      Budget()
        ..title = 'Home'
        ..planned = rs(1000),
    );
    final details = await f.activeBudget();
    expect(details.budget!.title, 'Home');
    expect(details.userBudget.planned, rs(1000));
    expect(details.userBudget.spent, rs(300));
  });

  test('applying a transaction creates the missing period budget', () async {
    final rent = await f.addCategory();
    await f.budgets.saveTemplate(Budget()..planned = rs(800), userId: f.userId);
    await f.applyToBudgets(
      userId: f.userId,
      categoryId: rent.id,
      amount: rs(100),
      date: f.midMonth,
    );
    expect((await f.activeBudget()).userBudget.planned, rs(800));
  });

  test('applying a transaction adds to tracked categories', () async {
    final rent = await f.addCategory();
    await f.addBudget(tracked: [rent]);
    await f.applyToBudgets(
      userId: f.userId,
      categoryId: rent.id,
      amount: rs(100),
      date: f.midMonth,
    );
    expect((await f.activeBudget()).userBudget.spent, rs(100));
  });

  test('adding categories counts their earlier spending', () async {
    final rent = await f.addCategory();
    final details = await f.addBudget();
    await f.addRawTransaction(rent, 120);
    await f.saveCategories(details, [limit(rent)]);
    final saved = await f.activeBudget();
    expect(saved.userBudget.spent, rs(120));
    expect(saved.categoryBudget!.single.categoryBudget.planned, rs(500));

    await f.saveCategories(saved, [limit(rent, 700)]);
    expect(
      (await f.activeBudget()).categoryBudget!.single.categoryBudget.planned,
      rs(700),
    );
  });

  test('view model saves, loads and selects categories', () async {
    final rent = await f.addCategory();
    final model = BudgetViewModel(
      budgets: f.budgets,
      categories: f.categories,
      session: f.session,
      saveBudget: f.saveBudget,
      saveCategories: f.saveCategories,
    );
    addTearDown(model.dispose);

    await model.save.execute((
      existing: null,
      form: {'title': 'Home', 'planned': '1000'},
    ));
    await model.loadBudgets.execute(null);
    expect(model.budgetList.single.budget!.period, 'monthly');
    expect(model.categoryList, hasLength(1));

    model.selectedCategories.value = [limit(rent)];
    await model.saveCategories.execute(model.budgetList.single);
    await model.loadBudgets.execute(null);
    model.selectCategories(model.budgetList.single.categoryBudget!);
    expect(model.selectedCategories.value.single.budget, rs(500));
  });

  test('detail view model updates spend and rejects bad input', () async {
    final id = (await f.addBudget()).userBudget.id;
    final model = BudgetDetailViewModel(budgets: f.budgets);
    addTearDown(model.dispose);

    await model.updateSpent.execute((userBudgetId: id, spent: '75'));
    expect(model.updateSpent.result.valueOrNull, rs(75));
    expect((await f.activeBudget()).userBudget.spent, rs(75));

    await model.updateSpent.execute((userBudgetId: id, spent: 'abc'));
    expect(model.updateSpent.error, isTrue);
  });

  test('editing an active budget updates its planned amount', () async {
    final template = (await f.addBudget()).budget!..planned = rs(1500);
    await f.saveBudget(template);
    final details = await f.activeBudget();
    expect(details.budget!.planned, rs(1500));
    expect(details.userBudget.planned, rs(1500));
  });

  test('removing one category and adding another applies both', () async {
    final rent = await f.addCategory();
    final food = await f.addCategory(name: 'Food');
    final details = await f.addBudget(tracked: [rent]);
    await f.saveCategories(details, [limit(food)]);
    final saved = await f.activeBudget();
    expect(saved.categoryBudget!.map((c) => c.category.id), [food.id]);
  });

  test('rollover copies the previous limits and runs once', () async {
    final rent = await f.addCategory();
    final id = await f.budgets.saveTemplate(
      Budget()..planned = rs(800),
      userId: f.userId,
    );
    final old = await f.budgets.savePeriodBudget(
      UserBudget()
        ..planned = rs(800)
        ..startDate = DateTime(2026, 11, 1)
        ..endDate = DateTime(2026, 11, 30),
      templateId: id,
      userId: f.userId,
    );
    await f.budgets.saveCategory(
      old,
      limit(rent, 300),
      spent: Money.zero,
      userId: f.userId,
    );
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
    await f.budgets.saveTemplate(Budget()..period = 'hourly', userId: f.userId);
    await f.ensurePeriods(now, userId: f.userId, now: now);
    await f.budgets.saveTemplate(Budget()..period = 'weekly', userId: f.userId);
    await f.ensurePeriods(now, userId: f.userId, now: now);
    expect(await f.budgets.getActive(now, userId: f.userId), hasLength(2));
  });

  test('other periods are not created', () async {
    await f.budgets.saveTemplate(Budget(), userId: f.userId);
    await f.ensurePeriods(
      DateTime(2027, 2, 1),
      userId: f.userId,
      now: DateTime(2026, 12, 10),
    );
    expect(await f.count(f.db.userBudgets), 0);
  });
}
