import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/budget/domain/save_budget_use_case.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/onboarding/domain/dashboard_config.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/money_plan_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';

class UserNotFoundException implements Exception {
  const UserNotFoundException();
}

class MissingStarterCategoryException implements Exception {
  const MissingStarterCategoryException(this.name);
  final String name;
}

Account starterAccount(StarterAccount type, {required String name}) {
  final (id, icon, typeName) = switch (type) {
    StarterAccount.cash => (2, '💵', 'Cash'),
    StarterAccount.bank => (4, '🏦', 'Savings Account'),
    StarterAccount.wallet => (9, '👛', 'Wallet'),
    StarterAccount.card => (3, '💳', 'Credit Card'),
  };
  return Account()
    ..name = name
    ..accountType =
        (AccountType()
          ..id = id
          ..icon = icon
          ..name = typeName);
}

class CompleteOnboardingUseCase {
  CompleteOnboardingUseCase({
    required UserRepository users,
    required SessionRepository session,
    required CategoryRepository categories,
    required AccountRepository accounts,
    required SettingsRepository settings,
    required SaveBudgetUseCase saveBudget,
    required CreateTransactionsUseCase createTransactions,
    required OnboardingDraftRepository drafts,
    required RunInTransaction runInTransaction,
    MoneyPlanRepository? plans,
  }) : _users = users,
       _session = session,
       _categories = categories,
       _accounts = accounts,
       _settings = settings,
       _saveBudget = saveBudget,
       _createTransactions = createTransactions,
       _drafts = drafts,
       _runInTransaction = runInTransaction,
       _plans = plans;

  final UserRepository _users;
  final SessionRepository _session;
  final CategoryRepository _categories;
  final AccountRepository _accounts;
  final SettingsRepository _settings;
  final SaveBudgetUseCase _saveBudget;
  final CreateTransactionsUseCase _createTransactions;
  final OnboardingDraftRepository _drafts;
  final RunInTransaction _runInTransaction;
  final MoneyPlanRepository? _plans;

  Future<void> call(OnboardingDraft draft) async {
    await _runInTransaction(() async {
      if (draft.quizOnly) {
        await _plans?.save(buildMoneyPlan(draft.quiz, persona: draft.persona));
        return;
      }

      final userId = _session.userId;
      final user = await _users.get(userId);
      if (user == null) throw const UserNotFoundException();

      final config = configureDashboard(
        persona: draft.persona,
        goals: draft.goals,
      );
      final called = draft.name?.trim();
      user
        ..personaType = draft.persona
        ..dashboardWidgets = config.dashboardWidgets
        ..bottomNavMenus = config.bottomNavMenus
        ..overflowMenus = config.overflowMenus;
      if (called != null && called.isNotEmpty) user.name = called;
      await _users.save(user);

      final categories = starterCategoriesFor(draft.areas, draft.persona);
      await _categories.saveAll(categories, userId: userId);

      final expense = draft.firstExpense;
      final chosen =
          draft.accounts.isEmpty
              ? [DraftAccount(StarterAccount.cash)]
              : draft.accounts;
      final paidFrom = draft.expenseAccount ?? chosen.first;
      late final String paidFromId;
      for (final entered in chosen) {
        final account = starterAccount(
          entered.type,
          name: accountLabel(entered, chosen),
        )..balance =
            entered.type == StarterAccount.card
                ? -entered.amount
                : entered.amount;
        await _accounts.save(account, userId: userId);
        if (entered.id == paidFrom.id) paidFromId = account.id;
      }

      await _settings.setMonthStartDay(draft.monthStartDay);
      if (draft.budget case final planned?) {
        await _saveBudget(
          Budget()
            ..title = draft.budgetTitle
            ..planned = planned
            ..period = draft.budgetPeriod,
        );
      }
      if (expense != null) {
        final category =
            categories.where((c) => c.name == expense.category).firstOrNull;
        if (category == null) {
          throw MissingStarterCategoryException(expense.category);
        }
        await _createTransactions([
          TransactionDraft(
            accountId: paidFromId,
            categoryId: category.id,
            amount: expense.amount,
            createdAt: expense.at,
          ),
        ]);
      }
      await _plans?.save(buildMoneyPlan(draft.quiz, persona: draft.persona));
    });
    if (!draft.quizOnly) await _session.markLoggedIn();
    await _drafts.clear();
  }
}
