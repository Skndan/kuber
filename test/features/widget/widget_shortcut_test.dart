import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fixture.dart';

void main() {
  WidgetShortcut tea({
    String id = 's1',
    String label = 'Tea',
    Money amount = const Money.rupees(15),
    String categoryId = 'food',
    String accountId = 'cash',
  }) => WidgetShortcut(
    id: id,
    label: label,
    amount: amount,
    categoryId: categoryId,
    accountId: accountId,
  );

  test('trims the label and keeps a positive amount', () {
    final shortcut = WidgetShortcut.validated(
      id: 's1',
      label: '  Tea  ',
      amount: rs(15),
      categoryId: 'food',
      accountId: 'cash',
    );
    expect(shortcut.label, 'Tea');
    expect(shortcut.amount, rs(15));
  });

  test('rejects a blank or long label and a non-positive amount', () {
    expect(
      () => WidgetShortcut.validated(
        id: 's1',
        label: '   ',
        amount: rs(15),
        categoryId: 'food',
        accountId: 'cash',
      ),
      throwsFormatException,
    );
    expect(
      () => WidgetShortcut.validated(
        id: 's1',
        label: 'This label is too long!',
        amount: rs(15),
        categoryId: 'food',
        accountId: 'cash',
      ),
      throwsFormatException,
    );
    expect(
      () => WidgetShortcut.validated(
        id: 's1',
        label: 'Tea',
        amount: Money.zero,
        categoryId: 'food',
        accountId: 'cash',
      ),
      throwsFormatException,
    );
  });

  test('survives a JSON round trip', () {
    final original = tea();
    final copy = WidgetShortcut.fromJson(original.toJson());
    expect(copy.id, original.id);
    expect(copy.label, original.label);
    expect(copy.amount, original.amount);
    expect(copy.categoryId, original.categoryId);
    expect(copy.accountId, original.accountId);
  });

  test('cash accounts match type id 2 or the name Cash', () {
    Account account({int? id, String? name}) =>
        Account()
          ..accountType =
              (AccountType()
                ..id = id
                ..name = name);

    expect(isCashAccount(account(id: 2, name: 'Wallet')), isTrue);
    expect(isCashAccount(account(id: 9, name: 'Cash')), isTrue);
    expect(isCashAccount(account(id: 4, name: 'Savings Account')), isFalse);
    expect(isCashAccount(Account()), isFalse);
  });

  group('prefs repository', () {
    late PrefsWidgetShortcutRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await LocalManager.preferencesInit();
      repo = PrefsWidgetShortcutRepository(LocalManager.instance);
    });

    test('loads an empty list when nothing is stored', () {
      expect(repo.load(), isEmpty);
    });

    test('saves and loads shortcuts', () async {
      await repo.save([tea()]);
      expect(repo.load().single.label, 'Tea');
      expect(repo.load().single.amount, rs(15));
    });

    test('unreadable JSON loads as an empty list', () async {
      await LocalManager.instance.setString(Pref.widgetShortcuts, '{bad');
      expect(repo.load(), isEmpty);
    });

    test('keeps at most 4 shortcuts', () async {
      await repo.save([
        for (var i = 0; i < 5; i++) tea(id: 's$i', label: 'Item$i'),
      ]);
      expect(repo.load(), hasLength(4));
      expect(repo.load().map((s) => s.id), ['s0', 's1', 's2', 's3']);
    });
  });
}
