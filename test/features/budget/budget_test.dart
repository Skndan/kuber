import 'package:kuber/product/db/schema/userBudget.schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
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

  test('reading budgets creates the missing period budget', () async {
    await f.budgets.saveTemplate(Budget()..planned = rs(800), userId: f.userId);
    expect((await f.activeBudget()).userBudget.planned, rs(800));
  });

  test('a budget with an unknown period gets no period budget', () async {
    await f.saveBudget(Budget()..period = 'hourly');
    expect(await f.count(f.db.budgets), 1);
    expect(await f.count(f.db.userBudgets), 0);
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
    await f.addCategory(name: 'Pay', type: CategoryType.credit);
    final model = BudgetViewModel(
      activeBudgets: f.activeBudgets,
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

    final now = DateTime.now();
    await model.loadBudgets.execute(DateTime(now.year, now.month));
    expect(model.budgetList, hasLength(1));
    model.selectedDateTime = DateTime(2000);
    await model.loadBudgets.execute(null);
    expect(model.budgetList, isEmpty);
  });

  test('the alert level is saved and kept when not moved', () async {
    final model = BudgetViewModel(
      activeBudgets: f.activeBudgets,
      categories: f.categories,
      session: f.session,
      saveBudget: f.saveBudget,
      saveCategories: f.saveCategories,
    );
    addTearDown(model.dispose);

    await model.save.execute((
      existing: null,
      form: {'title': 'Home', 'planned': '1000', 'alert': 0.8},
    ));
    final saved = (await f.activeBudget()).budget!;
    expect(saved.alert, 80);

    await model.save.execute((
      existing: saved,
      form: {'title': 'Home', 'planned': '1200', 'alert': null},
    ));
    expect((await f.activeBudget()).budget!.alert, 80);
  });

  test('editing an active budget updates its planned amount', () async {
    final template = (await f.addBudget()).budget!..planned = rs(1500);
    await f.saveBudget(template);
    final details = await f.activeBudget();
    expect(details.budget!.planned, rs(1500));
    expect(details.userBudget.planned, rs(1500));
  });

  test('changing the period moves the active budget to the new dates', () async {
    final now = DateTime(2026, 6, 10);
    final budget =
        Budget()
          ..title = 'Home'
          ..planned = rs(10000)
          ..period = 'monthly';
    await f.saveBudget(budget, now: now);
    await f.saveBudget(
      budget
        ..planned = rs(2000)
        ..period = 'weekly',
      now: now,
    );
    final active =
        (await f.budgets.getActive(now, userId: f.userId)).single.userBudget;
    expect(active.planned, rs(2000));
    expect(active.startDate, DateTime(2026, 6, 8));
    expect(active.endDate, DateTime(2026, 6, 14));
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
    await f.budgets.saveCategory(old, limit(rent, 300), userId: f.userId);
    final now = DateTime(2026, 12, 10);
    await f.ensurePeriods(now, userId: f.userId, now: now);
    await f.ensurePeriods(now, userId: f.userId, now: now);
    final d = (await f.budgets.getActive(now, userId: f.userId)).single;
    expect(d.userBudget.planned, rs(800));
    expect(d.categoryBudget!.single.categoryBudget.planned, rs(300));
  });

  test('a monthly budget uses the saved cycle start day', () async {
    await f.settings.setMonthStartDay(5);
    await f.saveBudget(
      Budget()
        ..title = 'Home'
        ..planned = rs(1000),
      now: DateTime(2026, 1, 10),
    );
    final details =
        (await f.activeBudgets(
          DateTime(2026, 1, 10),
          now: DateTime(2026, 1, 10),
        )).single;
    expect(details.userBudget.startDate, DateTime(2026, 1, 5));
    expect(details.userBudget.endDate, DateTime(2026, 2, 4));
  });

  test('saving a budget updates the active monthly period', () async {
    await f.saveBudget(
      Budget()..planned = rs(1000),
      now: DateTime(2026, 1, 10),
    );
    final template =
        (await f.activeBudgets(
          DateTime(2026, 1, 10),
          now: DateTime(2026, 1, 10),
        )).single.budget!;
    await f.settings.setMonthStartDay(5);
    template.planned = rs(1200);
    await f.saveBudget(template, now: DateTime(2026, 1, 10));
    expect(await f.count(f.db.userBudgets), 1);
    expect(
      (await f.activeBudgets(
        DateTime(2026, 1, 10),
        now: DateTime(2026, 1, 10),
      )).single.userBudget.planned,
      rs(1200),
    );
  });

  test('changing the cycle extends the current monthly period', () async {
    await f.saveBudget(
      Budget()..planned = rs(1000),
      now: DateTime(2026, 1, 10),
    );
    await f.applyMonthCycle(5, now: DateTime(2026, 1, 10));
    final current =
        (await f.activeBudgets(
          DateTime(2026, 1, 10),
          now: DateTime(2026, 1, 10),
        )).single.userBudget;
    expect(current.startDate, DateTime(2026, 1, 1));
    expect(current.endDate, DateTime(2026, 2, 4));
    expect(f.settings.monthStartDay, 5);

    final next =
        (await f.activeBudgets(
          DateTime(2026, 2, 5),
          now: DateTime(2026, 2, 5),
        )).single.userBudget;
    expect(next.startDate, DateTime(2026, 2, 5));
    expect(next.endDate, DateTime(2026, 3, 4));
  });

  test(
    'the current cycle loads with today so weekly budgets stay visible',
    () async {
      await f.settings.setMonthStartDay(5);
      final now = DateTime(2026, 2, 3);
      await f.saveBudget(
        Budget()
          ..period = 'weekly'
          ..planned = rs(100),
        now: now,
      );
      await f.saveBudget(Budget()..planned = rs(1000), now: now);
      final model = BudgetViewModel(
        activeBudgets: f.activeBudgets,
        categories: f.categories,
        session: f.session,
        saveBudget: f.saveBudget,
        saveCategories: f.saveCategories,
        monthStartDay: () => f.settings.monthStartDay,
        now: () => now,
      );
      addTearDown(model.dispose);
      model.selectedDateTime = DateTime(2026, 1, 5);
      await model.loadBudgets.execute(DateTime(2026, 1, 5));
      expect(
        model.budgetList.map((d) => d.budget!.period),
        containsAll(['weekly', 'monthly']),
      );
    },
  );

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

  test('updateBudgetForCategory replaces a matching limit', () {
    final rent = Category()..id = 'rent';
    final food = Category()..id = 'food';
    final limits = [
      CategoryBudgetData(categoryData: rent, budget: rs(100)),
      CategoryBudgetData(categoryData: food, budget: rs(50)),
    ];
    limits.updateBudgetForCategory(category: rent, newBudget: rs(200));
    expect(limits.first.budget, rs(200));
    expect(limits.last.budget, rs(50));
  });

  test('changing the cycle leaves weekly periods alone', () async {
    final now = DateTime(2026, 1, 10);
    await f.saveBudget(
      Budget()
        ..period = 'weekly'
        ..planned = rs(100),
      now: now,
    );
    final before =
        (await f.activeBudgets(now, now: now)).single.userBudget;
    await f.applyMonthCycle(5, now: now);
    final after = (await f.activeBudgets(now, now: now)).single.userBudget;
    expect(after.startDate, before.startDate);
    expect(after.endDate, before.endDate);
  });
}
