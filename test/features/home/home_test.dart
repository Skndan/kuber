import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/home/domain/card_content.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/features/onboarding/data/prefs_money_plan_repository.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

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

  test('recent expenses stop at ten', () async {
    final food = await f.addCategory();
    for (var i = 0; i < 12; i++) {
      await f.addRawTransaction(food, 10);
    }
    final model = HomeViewModel(
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: getSummary,
    );
    addTearDown(model.dispose);
    expect(await model.recentTransactions.first, hasLength(10));
  });

  test('view model exposes dashboard data', () async {
    final user = (await f.users.get(f.userId))!..personaType = 'Student';
    await f.users.save(user);
    await f.addAccount();
    final model = HomeViewModel(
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
    expect(model.cardContent!.mileage, 'Your Budget');

    await f.addBudget();
    await model.loadSummary.execute('monthly');
    expect(model.summary!.planned, rs(1000));
  });

  test('the summary follows changes made elsewhere', () async {
    final rent = await f.addCategory();
    await f.addBudget();
    final model = HomeViewModel(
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

  HomeViewModel homeModel() => HomeViewModel(
    accounts: f.accounts,
    budgets: f.budgets,
    transactions: f.transactions,
    users: f.users,
    session: f.session,
    getBudgetSummary: getSummary,
    plans: PrefsMoneyPlanRepository(LocalManager.instance),
    drafts: PrefsOnboardingDraftRepository(LocalManager.instance),
    settings: f.settings,
  );

  Future<void> waitForLists(HomeViewModel model) async {
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      if (model.accountList.isNotEmpty ||
          model.budgetList.isNotEmpty ||
          model.transactionList.isNotEmpty) {
        return;
      }
    }
  }

  test('the card falls back to a budget that exists', () async {
    await f.saveBudget(
      Budget()
        ..title = 'Week'
        ..planned = rs(2000)
        ..period = 'weekly',
    );
    final weekly = homeModel();
    addTearDown(weekly.dispose);
    await weekly.loadSummary.execute('monthly');
    expect(weekly.period, 'weekly');
    expect(weekly.budgetPeriods, ['weekly']);
    expect(weekly.summary!.planned, rs(2000));

    await f.saveBudget(
      Budget()
        ..title = 'Month'
        ..planned = rs(10000)
        ..period = 'monthly',
    );
    final both = homeModel();
    addTearDown(both.dispose);
    await both.loadSummary.execute('monthly');
    expect(both.period, 'monthly');
    expect(both.budgetPeriods, ['monthly', 'weekly']);
    expect(both.summary!.planned, rs(10000));
  });

  test(
    'checklist shows only missing items and hides when complete or dismissed',
    () async {
      final empty = homeModel();
      addTearDown(empty.dispose);
      await empty.loadSummary.execute('monthly');
      await waitForLists(empty);
      expect(empty.missingChecklist, [
        'Build my plan',
        'Add an account',
        'Set a budget',
        'Log an expense',
        'Turn on a reminder',
      ]);

      await f.addAccount();
      await f.addBudget();
      final rent = await f.addCategory();
      await f.addRawTransaction(rent, 40, at: DateTime.now());
      await f.settings.setReminderEnabled(true);
      await PrefsMoneyPlanRepository(LocalManager.instance).save((
        monthlyBudget: rs(1000),
        smallPerDayLimit: null,
        freedPerMonth: null,
        savingFor: SavingFor.trip,
        savingTarget: rs(2000),
        fixFirst: null,
        dailyTime: null,
        focusArea: null,
        obstacle: null,
      ));
      final done = homeModel();
      addTearDown(done.dispose);
      await done.loadSummary.execute('monthly');
      await waitForLists(done);
      expect(done.missingChecklist, isEmpty);
      expect(done.showChecklist, isFalse);

      final partial = homeModel();
      addTearDown(partial.dispose);
      await PrefsMoneyPlanRepository(LocalManager.instance).clear();
      await partial.loadSummary.execute('monthly');
      expect(partial.missingChecklist, ['Build my plan']);
      await partial.dismissChecklist();
      expect(partial.showChecklist, isFalse);
    },
  );

  test(
    'missed-days note appears after 2 days and not after I spent nothing',
    () async {
      final rent = await f.addCategory();
      await f.addRawTransaction(
        rent,
        40,
        at: DateTime.now().subtract(const Duration(days: 3)),
      );
      final model = homeModel();
      addTearDown(model.dispose);
      await model.loadSummary.execute('monthly');
      for (var i = 0; i < 50 && model.transactionList.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(model.showMissedDays, isTrue);
      await model.markSpentNothing();
      expect(model.showMissedDays, isFalse);
    },
  );

  test(
    'building a plan from home leaves accounts, categories and budgets unchanged',
    () async {
      await f.addAccount();
      await f.addCategory();
      await f.addBudget();
      final accounts = await f.count(f.db.accounts);
      final categories = await f.count(f.db.categories);
      final budgets = await f.count(f.db.budgets);
      final model = homeModel();
      addTearDown(model.dispose);
      await model.startPlanQuiz();
      final drafts = PrefsOnboardingDraftRepository(LocalManager.instance);
      final draft =
          drafts.load()
            ..quiz =
                (QuizAnswers()
                  ..savingFor = SavingFor.emergency
                  ..savingTarget = rs(5000));
      await CompleteOnboardingUseCase(
        users: f.users,
        session: f.session,
        categories: f.categories,
        accounts: f.accounts,
        settings: f.settings,
        saveBudget: f.saveBudget,
        createTransactions: f.createTransactions,
        drafts: drafts,
        plans: PrefsMoneyPlanRepository(LocalManager.instance),
        runInTransaction: f.db.transaction,
      )(draft);

      expect(await f.count(f.db.accounts), accounts);
      expect(await f.count(f.db.categories), categories);
      expect(await f.count(f.db.budgets), budgets);
      expect(
        PrefsMoneyPlanRepository(LocalManager.instance).load()?.savingFor,
        SavingFor.emergency,
      );
    },
  );

  test(
    'breakdown uses real spend, subtracts refunds and ignores transfers',
    () {
      final food =
          Category()
            ..name = 'Food'
            ..type = CategoryType.debit;
      final travel =
          Category()
            ..name = 'Travel'
            ..type = CategoryType.debit;
      Transaction row({
        required Category category,
        required int amount,
        TransactionKind kind = TransactionKind.expense,
      }) =>
          Transaction()
            ..category = category
            ..amount = rs(amount)
            ..kind = kind;

      final totals = spendByCategory([
        row(category: food, amount: 200),
        row(category: food, amount: 40, kind: TransactionKind.refund),
        row(category: travel, amount: 80),
        row(category: food, amount: 500, kind: TransactionKind.transfer),
      ]);
      expect(totals.map((t) => t.category.name), ['Food', 'Travel']);
      expect(totals.first.amount, rs(160));
      expect(totals.last.amount, rs(80));
    },
  );
}
