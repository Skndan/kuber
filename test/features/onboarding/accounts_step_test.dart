import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/features/onboarding/presentation/steps/budget_step.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/theme/material_theme.dart';

Widget _app(
  OnboardingDraft draft, {
  ThemeData? theme,
  double textScale = 1,
  Widget? header,
}) {
  return MaterialApp(
    theme: theme ?? MaterialTheme().light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: Scaffold(
        body: KeypadHost(
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: StatefulBuilder(
              builder: (context, setState) {
                DraftAccount find(String id) =>
                    draft.accounts.firstWhere((a) => a.id == id);
                return AccountsStep(
                  header: header,
                  accounts: draft.accounts,
                  onAdd: (type) {
                    final account = draft.addAccount(type);
                    setState(() {});
                    return account.id;
                  },
                  onRemove:
                      (id) => setState(() => draft.accounts.remove(find(id))),
                  onAmount:
                      (id, amount) => setState(() => find(id).amount = amount),
                  onName: (id, name) => setState(() => find(id).name = name),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

OnboardingDraft _draft(List<DraftAccount> accounts) =>
    OnboardingDraft()..accounts = accounts;

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _type(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    await tester.tap(
      find.descendant(of: find.byType(Keypad), matching: find.text(key)),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping a tile adds it and types straight into it', (
    tester,
  ) async {
    _phone(tester);
    final draft = _draft([DraftAccount(StarterAccount.bank)]);
    await tester.pumpWidget(_app(draft));

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsOneWidget);
    await _type(tester, '250.5');
    expect(draft.accounts.last.type, StarterAccount.cash);
    expect(draft.accounts.last.amount, const Money(25050));
  });

  testWidgets('a second bank gets its own amount and name', (tester) async {
    _phone(tester);
    final draft = _draft([
      DraftAccount(StarterAccount.bank, amount: const Money.rupees(20000)),
    ]);
    await tester.pumpWidget(_app(draft));

    await tester.ensureVisible(find.text('Add bank'));
    await tester.tap(find.text('Add bank'));
    await tester.pumpAndSettle();
    await _type(tester, '3000');
    expect(find.text('Bank account 2'), findsOneWidget);

    // The names sit flush on the keypad, in its colour.
    final strip =
        find
            .ancestor(
              of: find.ancestor(
                of: find.text('SBI'),
                matching: find.byType(ChoiceChip),
              ),
              matching: find.byType(Material),
            )
            .first;
    final keypad = find.byType(Keypad);
    expect(tester.getRect(strip).bottom, tester.getRect(keypad).top);
    expect(tester.getSize(strip).width, tester.getSize(keypad).width);
    expect(
      tester.widget<Material>(strip).color,
      MaterialTheme().light().colorScheme.surfaceContainer,
    );

    await tester.tap(find.text('SBI'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsOneWidget);
    expect(draft.accounts.map((a) => a.name), [null, 'SBI']);
    expect(draft.accounts.map((a) => a.amount), const [
      Money.rupees(20000),
      Money.rupees(3000),
    ]);
  });

  testWidgets('a name can be typed', (tester) async {
    _phone(tester);
    final draft = _draft([DraftAccount(StarterAccount.bank)]);
    await tester.pumpWidget(_app(draft));
    await tester.tap(find.text('Bank account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name it'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Salary',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(draft.accounts.single.name, 'Salary');
    expect(tester.takeException(), isNull);
  });

  testWidgets('dues on every card come off the total', (tester) async {
    _phone(tester);
    final draft = _draft([
      DraftAccount(StarterAccount.bank, amount: const Money.rupees(20000)),
      DraftAccount(StarterAccount.card, amount: const Money.rupees(1000)),
    ]);
    await tester.pumpWidget(_app(draft));

    await tester.ensureVisible(find.text('Add card'));
    await tester.tap(find.text('Add card'));
    await tester.pumpAndSettle();
    await _type(tester, '5000');
    expect(find.text('Credit card 2 due'), findsOneWidget);
    expect(find.text('After ₹6,000 for your cards.'), findsOneWidget);
    expect(availableMoney(draft.accounts), const Money.rupees(14000));
  });

  testWidgets('a tile can be removed while typing, but one always stays', (
    tester,
  ) async {
    _phone(tester);
    final draft = _draft([
      DraftAccount(StarterAccount.cash, amount: const Money.rupees(500)),
      DraftAccount(StarterAccount.bank),
    ]);
    await tester.pumpWidget(_app(draft));

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Cash'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsNothing);
    expect(draft.accounts.single.type, StarterAccount.bank);
    expect(find.byTooltip('Remove Bank account'), findsNothing);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('500'), findsNothing);
  });

  testWidgets('the header scrolls away with the content', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        _draft([DraftAccount(StarterAccount.cash)]),
        header: const SizedBox(key: Key('header'), height: 208),
      ),
    );
    final header = find.byKey(const Key('header'), skipOffstage: false);
    final before = tester.getTopLeft(header).dy;
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(header).dy, lessThan(before));
  });

  for (final theme in [MaterialTheme().light(), MaterialTheme().dark()]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('fits 360dp ${theme.brightness.name} ${scale}x text', (
        tester,
      ) async {
        _phone(tester);
        await tester.pumpWidget(
          _app(
            _draft([
              for (final type in StarterAccount.values)
                DraftAccount(type, amount: const Money.rupees(999999999)),
            ]),
            theme: theme,
            textScale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
        final list = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.byTooltip('Remove Cash'),
          100,
          scrollable: list,
        );
        await tester.ensureVisible(find.text('Cash'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cash'));
        await tester.pumpAndSettle();
        expect(find.byType(Keypad), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('for your card.'),
          100,
          scrollable: list,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('no amounts means nothing to compare', () {
    expect(availableMoney([DraftAccount(StarterAccount.cash)]), isNull);
    expect(availableMoney([]), isNull);
  });

  test('the budget line says how the plan fits', () {
    const budget = Money.rupees(8000);
    expect(
      budgetFitCopy(budget, const Money.rupees(20000)),
      'You have ₹20,000 now. This budget leaves ₹12,000 untouched.',
    );
    expect(
      budgetFitCopy(budget, const Money.rupees(5000)),
      'You have ₹5,000 now. The other ₹3,000 has to come in this month.',
    );
    expect(budgetFitCopy(budget, budget), contains('uses all of it'));
    expect(budgetFitCopy(budget, Money.zero), contains('still to come'));
  });
}
