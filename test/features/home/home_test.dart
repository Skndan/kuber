import '../../support/fake_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/home/domain/card_content.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late GetBudgetSummaryUseCase getSummary;

  setUp(() async {
    f = await Fixture.create();
    getSummary = GetBudgetSummaryUseCase(
      activeBudgets: f.activeBudgets,
      transactions: f.transactions,
      session: f.session,
    );
  });

  test('card labels follow the persona with a fallback', () {
    expect(cardContentFor('Salaried').mileage, 'Salary Budget');
    expect(cardContentFor('').mileage, 'Your Budget');
  });

  test('there is no summary without a budget for the period', () async {
    expect(await getSummary('monthly'), isNull);
    await f.addBudget();
    expect(await getSummary('weekly'), isNull);
  });

  test('summarizes the active budget', () async {
    final rent = await f.addCategory();
    final salary = await f.addCategory(name: 'Pay', type: CategoryType.credit);
    final budget = (await f.addBudget(planned: 1000)).userBudget;
    final now = budget.endDate.subtract(const Duration(days: 4));
    await f.addRawTransaction(rent, 60, at: now);
    await f.addRawTransaction(rent, 40, at: now.add(const Duration(hours: 9)));
    await f.addRawTransaction(
      rent,
      300,
      at: now.subtract(const Duration(days: 1)),
    );
    await f.addRawTransaction(salary, 900, at: now);

    final summary = (await getSummary('monthly', now: now))!;
    expect(summary.planned, rs(1000));
    expect(summary.remaining, rs(600));
    expect(summary.spentToday, rs(100));
    expect(
      summary.dailyAverage,
      summary.remaining ~/ daysLeft(budget.startDate, budget.endDate),
    );

    final later =
        (await getSummary('monthly', now: now.add(const Duration(hours: 10))))!;
    expect(later.dailyAverage, summary.dailyAverage);
  });

  test(
    'today spend counts every debit today, including untracked categories',
    () async {
      final rent = await f.addCategory();
      final food = await f.addCategory(name: 'Food');
      final salary = await f.addCategory(
        name: 'Pay',
        type: CategoryType.credit,
      );
      await f.addBudget(planned: 1000, tracked: [rent]);
      final now = DateTime.now();
      await f.addRawTransaction(rent, 40, at: now);
      await f.addRawTransaction(food, 60, at: now);
      await f.addRawTransaction(salary, 900, at: now);

      final summary = (await getSummary('monthly', now: now))!;
      expect(summary.spentToday, rs(100));
      expect(summary.spentTodayTracked, rs(40));
      expect(summary.untrackedToday, rs(60));
      expect(summary.remaining, rs(960));
    },
  );

  test('daily funds spread remaining across the whole month', () async {
    final rent = await f.addCategory();
    final budget = (await f.addBudget(planned: 1000)).userBudget;
    await f.addRawTransaction(rent, 248, at: budget.endDate);

    final summary = (await getSummary('monthly', now: budget.endDate))!;
    final daysInMonth = daysLeft(budget.startDate, budget.endDate);
    expect(summary.remaining, rs(752));
    expect(summary.spentToday, rs(248));
    expect(summary.dailyAverage, isNot(summary.remaining));
    expect(summary.dailyAverage, summary.remaining ~/ daysInMonth);
  });

  test('view model exposes dashboard data', () async {
    final user = (await f.users.get(f.userId))!..personaType = 'Student';
    await f.users.save(user);
    await f.addAccount();
    final model = HomeViewModel(
      auth: FakeAuthRepository(),
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: getSummary,
    );
    addTearDown(model.dispose);

    expect(await model.accounts.first, hasLength(1));
    expect(await model.budgetTemplates.first, isEmpty);
    expect(await model.recentTransactions.first, isEmpty);

    await model.loadSummary.execute('monthly');
    expect(model.loadSummary.completed, isTrue);
    expect(model.loadSummary.result.valueOrNull, isNull);
    expect(model.cardContent!.mileage, 'Monthly Budget');

    await f.addBudget();
    await model.loadSummary.execute('monthly');
    expect(model.summary!.planned, rs(1000));
  });

  test('the summary follows changes made elsewhere', () async {
    final rent = await f.addCategory();
    await f.addBudget();
    final model = HomeViewModel(
      auth: FakeAuthRepository(),
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: getSummary,
    );
    addTearDown(model.dispose);

    Future<void> waitFor(int remaining) async {
      for (
        var i = 0;
        i < 100 && model.summary?.remaining != rs(remaining);
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(model.summary!.remaining, rs(remaining));
    }

    await model.loadSummary.execute('monthly');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await f.addRawTransaction(rent, 100);
    await waitFor(900);

    final reload = model.loadSummary.execute('monthly');
    await f.addRawTransaction(rent, 100);
    await reload;
    await waitFor(800);
  });

  test('the summary follows category tracking changes', () async {
    final rent = await f.addCategory();
    final food = await f.addCategory(name: 'Food');
    final details = await f.addBudget(planned: 1000, tracked: [rent]);
    await f.addRawTransaction(food, 60, at: DateTime.now());
    final model = HomeViewModel(
      auth: FakeAuthRepository(),
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: getSummary,
    );
    addTearDown(model.dispose);

    Future<void> waitFor(int remaining) async {
      for (
        var i = 0;
        i < 100 && model.summary?.remaining != rs(remaining);
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(model.summary!.remaining, rs(remaining));
    }

    await model.loadSummary.execute('monthly');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(model.summary!.remaining, rs(1000));
    expect(model.summary!.untrackedToday, rs(60));

    await f.saveCategories(details, [
      CategoryBudgetData(categoryData: rent, budget: rs(500)),
      CategoryBudgetData(categoryData: food, budget: rs(500)),
    ]);
    await waitFor(940);
    expect(model.summary!.spentTodayTracked, rs(60));
    expect(model.summary!.untrackedToday, Money.zero);
  });
}
