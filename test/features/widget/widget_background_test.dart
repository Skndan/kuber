import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/widget_background.dart';

void main() {
  test('kuber://log?id=abc logs abc', () async {
    String? logged;
    await handleWidgetUri(
      Uri.parse('kuber://log?id=abc'),
      log: (id) async => logged = id,
    );
    expect(logged, 'abc');
  });

  test('other hosts do nothing', () async {
    var calls = 0;
    await handleWidgetUri(
      Uri.parse('kuber://settings'),
      log: (_) async => calls++,
    );
    await handleWidgetUri(null, log: (_) async => calls++);
    await handleWidgetUri(Uri.parse('kuber://log'), log: (_) async => calls++);
    expect(calls, 0);
  });

  test('the notification names the amount, shortcut and time', () {
    final message = savedMessage(
      WidgetShortcut.validated(
        id: '1',
        label: 'Tea',
        amount: const Money.rupees(15),
        categoryId: 'food',
        accountId: 'cash',
      ),
      DateTime(2027, 1, 1, 17, 24),
    );
    expect(message.title, '₹15 added for Tea');
    expect(message.body, matches(RegExp(r'^Cash expense, 5:24\sPM$')));
  });

  test('quick taps run one after the other, even when one fails', () async {
    final order = <String>[];
    final first = runInOrder(() async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      order.add('first');
      throw const FormatException('failed');
    });
    final second = runInOrder(() async => order.add('second'));
    await expectLater(first, throwsFormatException);
    await second;
    expect(order, ['first', 'second']);
  });
}
