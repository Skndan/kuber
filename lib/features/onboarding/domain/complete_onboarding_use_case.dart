import 'package:kuber/core/database/run_in_transaction.dart';
import 'package:kuber/core/money/money.dart';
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

Account starterAccount(StarterAccount type) {
  final (name, id, icon, typeName) = switch (type) {
    StarterAccount.cash => ('Cash', 2, '💵', 'Cash'),
    StarterAccount.bank => ('Bank account', 4, '🏦', 'Savings Account'),
    StarterAccount.wallet => ('UPI wallet', 9, '👛', 'Wallet'),
    StarterAccount.card => ('Credit card', 3, '💳', 'Credit Card'),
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
      user
        ..personaType = draft.persona
        ..dashboardWidgets = config.dashboardWidgets
        ..bottomNavMenus = config.bottomNavMenus
        ..overflowMenus = config.overflowMenus;
      await _users.save(user);

      final categories = starterCategoriesFor(draft.areas, draft.persona);
      await _categories.saveAll(categories, userId: userId);

      final expense = draft.firstExpense;
      final chosen =
          draft.accounts.isEmpty
              ? {StarterAccount.cash: Money.zero}
              : Map<StarterAccount, Money>.from(draft.accounts);
      if (expense != null) {
        chosen.putIfAbsent(expense.account, () => Money.zero);
      }
      final accounts = <StarterAccount, Account>{};
      for (final MapEntry(key: type, value: entered) in chosen.entries) {
        final now = type == StarterAccount.card ? -entered : entered;
        final opening = expense?.account == type ? now + expense!.amount : now;
        final account = starterAccount(type)..balance = opening;
        await _accounts.save(account, userId: userId);
        accounts[type] = account;
      }

      await _settings.setMonthStartDay(draft.monthStartDay);
      if (draft.monthlyBudget case final planned?) {
        await _saveBudget(
          Budget()
            ..title = 'Monthly budget'
            ..planned = planned
            ..period = 'monthly',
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
            accountId: accounts[expense.account]!.id,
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
