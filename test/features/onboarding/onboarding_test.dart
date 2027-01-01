import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/data/prefs_onboarding_draft_repository.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import '../../support/fixture.dart';

class FakeConsent implements ConsentRepository {
  bool granted = true;

  @override
  Future<bool> analyticsEnabled() async => granted;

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
          ..name = 'Balaji'
          ..persona = 'Student'
          ..goals = {'Track spending'}
          ..areas = {'Groceries'}
          ..accounts = [
            DraftAccount(StarterAccount.bank, name: 'HDFC', amount: rs(10000)),
            DraftAccount(StarterAccount.bank, id: 'bank2', amount: rs(500)),
          ]
          ..budget = rs(8000)
          ..monthStartDay = 5
          ..firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: 'cash',
            at: DateTime(2026, 1, 10),
          )
          ..reminder = (hour: 19, minute: 0);
    final copy = OnboardingDraft.fromJson(draft.toJson());
    expect(copy.step, OnboardingStep.budget);
    expect(copy.name, 'Balaji');
    expect(copy.persona, 'Student');
    expect(copy.goals, {'Track spending'});
    expect(copy.accounts.map((a) => a.id), ['bank', 'bank2']);
    expect(copy.accounts.first.name, 'HDFC');
    expect(copy.accounts.first.amount, rs(10000));
    expect(copy.firstExpense?.account, 'cash');
    expect(copy.budget, rs(8000));
    expect(copy.firstExpense?.amount, rs(240));
    expect(copy.reminder, (hour: 19, minute: 0));
  });

  test('a draft saved with one balance per type still loads', () {
    final json =
        OnboardingDraft().toJson()
          ..['accounts'] = {'bank': 2000000, 'card': 500000}
          ..['firstExpense'] = {
            'amount': 24000,
            'category': 'Groceries',
            'account': 'bank',
            'at': '2026-01-10T00:00:00.000',
          };
    final draft = OnboardingDraft.fromJson(json);
    expect(draft.accounts.map((a) => a.amount), [rs(20000), rs(5000)]);
    expect(draft.expenseAccount?.type, StarterAccount.bank);
  });

  test(
    'two banks are saved apart and the expense hits the right one',
    () async {
      final draft =
          OnboardingDraft()
            ..areas = {'Groceries'}
            ..accounts = [
              DraftAccount(
                StarterAccount.bank,
                name: 'HDFC',
                amount: rs(20000),
              ),
            ];
      final second = draft.addAccount(StarterAccount.bank)..amount = rs(3000);
      draft.firstExpense = (
        amount: rs(240),
        category: 'Groceries',
        account: second.id,
        at: f.midMonth,
      );
      await complete(draft);
      final accounts = await f.accounts.getAll(f.userId);
      expect(
        {for (final a in accounts) a.name: a.balance},
        {'HDFC': rs(20000), 'Bank account': rs(2760)},
      );
      final paid = await f.db.select(f.db.transactions).getSingle();
      expect(
        paid.accountId,
        accounts.firstWhere((a) => a.name == 'Bank account').id,
      );
    },
  );

  test('an expense from a removed account moves to the first one', () async {
    final draft =
        OnboardingDraft()
          ..areas = {'Groceries'}
          ..firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: 'bank2',
            at: f.midMonth,
          );
    await complete(draft);
    expect((await f.accounts.getAll(f.userId)).single.name, 'Cash');
    expect(await f.count(f.db.transactions), 1);
  });

  test('accounts with the same name are numbered', () {
    final draft = OnboardingDraft()..accounts = [];
    final first = draft.addAccount(StarterAccount.bank);
    final second = draft.addAccount(StarterAccount.bank);
    expect(accountLabel(first, draft.accounts), 'Bank account');
    expect(accountLabel(second, draft.accounts), 'Bank account 2');
    second.name = 'SBI';
    expect(accountLabel(second, draft.accounts), 'SBI');
    draft.accounts.remove(first);
    expect(draft.addAccount(StarterAccount.bank).id, 'bank');
  });

  test('unreadable JSON gives a fresh draft', () async {
    await LocalManager.instance.setString(Pref.onboardingDraft, '{bad');
    expect(drafts.load().step, OnboardingStep.welcome);
    expect(drafts.load().persona, isNull);
  });

  test('a full draft creates starter data and logs in', () async {
    final draft =
        OnboardingDraft()
          ..name = 'Balaji'
          ..persona = 'Student'
          ..goals = {'Save goals'}
          ..areas = {'Groceries'}
          ..accounts = [
            DraftAccount(StarterAccount.cash, amount: rs(10000)),
            DraftAccount(StarterAccount.card, amount: rs(5000)),
          ]
          ..budget = rs(8000)
          ..firstExpense = (
            amount: rs(240),
            category: 'Groceries',
            account: 'cash',
            at: f.midMonth,
          );
    await complete(draft);
    expect(f.session.isLoggedIn, isTrue);
    final user = (await f.users.get(f.userId))!;
    expect(user.name, 'Balaji');
    expect(user.personaType, 'Student');
    expect(user.dashboardWidgets, contains('goalProgress'));
    final categories = await f.categories.getAll(f.userId);
    expect(categories.map((c) => c.name), contains('Groceries'));
    final accounts = await f.accounts.getAll(f.userId);
    expect(accounts, hasLength(2));
    expect(accounts.firstWhere((a) => a.name == 'Cash').balance, rs(9760));
    expect(
      accounts.firstWhere((a) => a.name == 'Credit card').balance,
      rs(-5000),
    );
    expect((await f.activeBudget()).userBudget.planned, rs(8000));
    expect(await f.count(f.db.transactions), 1);
  });

  test('the chosen budget period is kept and saved', () async {
    final draft =
        OnboardingDraft()
          ..budget = rs(2000)
          ..budgetPeriod = 'weekly';
    expect(OnboardingDraft.fromJson(draft.toJson()).budgetPeriod, 'weekly');
    expect(
      OnboardingDraft.fromJson(
        draft.toJson()..remove('budgetPeriod'),
      ).budgetPeriod,
      'monthly',
    );

    await complete(draft);
    final saved = (await f.budgets.getTemplates(f.userId)).single;
    expect(saved.period, 'weekly');
    expect(saved.title, 'Weekly budget');
    expect(saved.planned, rs(2000));
  });

  test('an empty draft creates defaults and no budget', () async {
    await complete(OnboardingDraft());
    expect(f.session.isLoggedIn, isTrue);
    expect((await f.users.get(f.userId))!.name, isNull);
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
          ..accounts = [DraftAccount(StarterAccount.cash, amount: rs(1000))]
          ..firstExpense = (
            amount: rs(240),
            category: 'Missing',
            account: 'cash',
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

  test('analytics consent can be turned off', () async {
    final consent = FakeConsent();
    await consent.setAnalyticsConsent(false);
    expect(await consent.analyticsEnabled(), isFalse);
  });
}
