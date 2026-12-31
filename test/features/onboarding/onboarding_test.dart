import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/consent_viewmodel.dart';

import '../../support/fixture.dart';

class FakeConsent implements ConsentRepository {
  bool? granted;

  @override
  Future<void> setAnalyticsConsent(bool granted) async =>
      this.granted = granted;
}

void main() {
  late Fixture f;
  late CompleteOnboardingUseCase complete;
  late PrefsOnboardingDraftRepository drafts;

  setUp(() async {
    f = await Fixture.create();
    drafts = PrefsOnboardingDraftRepository(LocalManager.instance);
    complete = CompleteOnboardingUseCase(
      users: f.users,
      session: f.session,
      categories: f.categories,
      accounts: f.accounts,
      settings: f.settings,
      saveBudget: f.saveBudget,
      createTransactions: f.createTransactions,
      drafts: drafts,
      runInTransaction: f.db.transaction,
    );
  });

  test('a draft survives a JSON round trip', () {
    final draft =
        OnboardingDraft()
          ..step = OnboardingStep.budget
          ..persona = 'Student'
          ..goals = {'Track spending'}
          ..areas = {'Groceries'}
          ..accounts = {StarterAccount.cash: rs(10000)}
          ..monthlyBudget = rs(8000)
          ..monthStartDay = 5
          ..firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: StarterAccount.cash,
            at: DateTime(2026, 1, 10),
          )
          ..reminder = (hour: 19, minute: 0);
    final copy = OnboardingDraft.fromJson(draft.toJson());
    expect(copy.step, OnboardingStep.budget);
    expect(copy.persona, 'Student');
    expect(copy.goals, {'Track spending'});
    expect(copy.accounts[StarterAccount.cash], rs(10000));
    expect(copy.monthlyBudget, rs(8000));
    expect(copy.firstExpense?.amount, rs(240));
    expect(copy.reminder, (hour: 19, minute: 0));
  });

  test('unreadable JSON gives a fresh draft', () async {
    await LocalManager.instance.setString(Pref.onboardingDraft, '{bad');
    expect(drafts.load().step, OnboardingStep.welcome);
    expect(drafts.load().persona, isNull);
  });

  test('a full draft creates starter data and logs in', () async {
    final draft =
        OnboardingDraft()
          ..persona = 'Student'
          ..goals = {'Save goals'}
          ..areas = {'Groceries'}
          ..accounts = {
            StarterAccount.cash: rs(10000),
            StarterAccount.card: rs(5000),
          }
          ..monthlyBudget = rs(8000)
          ..firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: StarterAccount.cash,
            at: f.midMonth,
          );
    await complete(draft);
    expect(f.session.isLoggedIn, isTrue);
    final user = (await f.users.get(f.userId))!;
    expect(user.personaType, 'Student');
    expect(user.dashboardWidgets, contains('goalProgress'));
    final categories = await f.categories.getAll(f.userId);
    expect(categories.map((c) => c.name), contains('Groceries'));
    final accounts = await f.accounts.getAll(f.userId);
    expect(accounts, hasLength(2));
    expect(
      accounts.firstWhere((a) => a.name == 'Cash').balance,
      rs(10000),
    );
    expect(
      accounts.firstWhere((a) => a.name == 'Credit card').balance,
      rs(-5000),
    );
    expect((await f.activeBudget()).userBudget.planned, rs(8000));
    expect(await f.count(f.db.transactions), 1);
  });

  test('an empty draft creates defaults and no budget', () async {
    await complete(OnboardingDraft());
    expect(f.session.isLoggedIn, isTrue);
    expect(await f.categories.getAll(f.userId), isNotEmpty);
    final accounts = await f.accounts.getAll(f.userId);
    expect(accounts.single.name, 'Cash');
    expect(accounts.single.balance, Money.zero);
    expect(await f.budgets.watchTemplates(f.userId).first, isEmpty);
    expect(await f.count(f.db.transactions), 0);
  });

  test('a failure halfway leaves no rows and does not log in', () async {
    final draft =
        OnboardingDraft()
          ..areas = {'Groceries'}
          ..accounts = {StarterAccount.cash: rs(1000)}
          ..firstExpense = (
            amount: rs(240),
            category: 'Missing',
            account: StarterAccount.cash,
            at: f.midMonth,
          );
    await expectLater(complete(draft), throwsException);
    expect(f.session.isLoggedIn, isFalse);
    expect(await f.categories.getAll(f.userId), isEmpty);
    expect(await f.accounts.getAll(f.userId), isEmpty);
    expect(await f.count(f.db.transactions), 0);
  });

  test('fails without a stored user', () async {
    await f.session.clear();
    await expectLater(
      complete(OnboardingDraft()),
      throwsA(isA<UserNotFoundException>()),
    );
    expect(f.session.isLoggedIn, isFalse);
  });

  test('consent view model stores the choice', () async {
    final consent = FakeConsent();
    final model = ConsentViewModel(consent: consent);
    addTearDown(model.dispose);
    await model.save.execute(true);
    expect(consent.granted, isTrue);
  });
}
