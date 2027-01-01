import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/presentation/widgets/bubble_pile.dart';
import 'package:kuber/features/home/presentation/widgets/month_poster.dart';
import 'package:kuber/features/onboarding/domain/starter_categories.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

({Category category, Money amount}) _row(String name, int rupees) => (
  category:
      Category()
        ..name = name
        ..icon = '🍕'
        ..color = 4294198070,
  amount: Money.rupees(rupees),
);

void main() {
  group('pileBubbles', () {
    for (final width in [240.0, 320.0, 700.0]) {
      for (final values in [
        [100.0],
        [100.0, 100.0, 100.0, 100.0, 100.0, 100.0],
        [9000.0, 400.0, 120.0, 60.0, 5.0, 1.0],
        [500.0, 480.0, 90.0, 80.0, 10.0, 900.0],
      ]) {
        test('$values stay apart and inside $width', () {
          final pile = pileBubbles(values, width);
          expect(pile.spots, hasLength(values.length));
          for (final (i, a) in pile.spots.indexed) {
            expect(a.radius, greaterThanOrEqualTo(minBubbleRadius));
            expect(a.center.dx - a.radius, greaterThanOrEqualTo(0));
            expect(a.center.dx + a.radius, lessThanOrEqualTo(width));
            expect(a.center.dy - a.radius, greaterThanOrEqualTo(0));
            expect(a.center.dy + a.radius, lessThanOrEqualTo(pile.height));
            for (final b in pile.spots.skip(i + 1)) {
              expect(
                (a.center - b.center).distance,
                greaterThan(a.radius + b.radius),
              );
            }
          }
          expect(pile.height, lessThan(420));
        });
      }
    }

    test('a bigger value gets a bigger bubble', () {
      final spots = pileBubbles([300, 200, 100], 320).spots;
      expect(spots[0].radius, greaterThan(spots[1].radius));
      expect(spots[1].radius, greaterThan(spots[2].radius));
    });
  });

  test('small categories share a bubble, but a watched one never does', () {
    final rows = [for (var i = 0; i < 9; i++) _row('C$i', 900 - i * 100)];
    final bubbles = spendBubbles(rows, watched: {'C8'});
    expect(bubbles.map((b) => b.name), [
      'C0',
      'C1',
      'C2',
      'C3',
      'C8',
      'Everything else',
    ]);
    expect(bubbles[4].watched, isTrue);
    expect(
      bubbles.fold(Money.zero, (sum, b) => sum + b.amount),
      rows.fold(Money.zero, (sum, r) => sum + r.amount),
    );
  });

  test('a quiz area covers its spending categories only', () {
    expect(spendCategoriesIn('Food & Dining'), {
      'Dining Out',
      'Coffee & Snacks',
      'Takeaways',
    });
    expect(spendCategoriesIn('Unknown'), isEmpty);
  });

  Future<void> pump(WidgetTester tester, Widget poster, {double text = 1}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(text)),
            child: Scaffold(body: SingleChildScrollView(child: poster)),
          ),
        ),
      );

  testWidgets('a tap shows the amount, share and plan note', (tester) async {
    await pump(
      tester,
      MonthPoster(
        rows: [_row('Groceries', 750), _row('Dining Out', 250)],
        watchedArea: 'Food & Dining',
        watched: const {'Dining Out'},
        onLog: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('🍕 Groceries'), findsOneWidget);
    expect(find.text('75% of this month.'), findsOneWidget);
    expect(find.textContaining('🎉'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Dining Out, ₹250'));
    await tester.pumpAndSettle();
    expect(find.text('🍕 Dining Out'), findsOneWidget);
    expect(
      find.text('25% of this month. You picked this one to cut down.'),
      findsOneWidget,
    );
    expect(find.text('👆 Tap a bubble'), findsNothing);
  });

  testWidgets('an untouched focus area is a small win', (tester) async {
    await pump(
      tester,
      MonthPoster(
        rows: [_row('Groceries', 40)],
        watchedArea: 'Food & Dining',
        watched: const {'Dining Out'},
        onLog: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('🎉 Nothing on Food & Dining yet'), findsOneWidget);
  });

  testWidgets('with no spending it offers to log one', (tester) async {
    var logged = 0;
    await pump(tester, MonthPoster(rows: const [], onLog: () => logged++));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log an expense'));
    expect(logged, 1);
  });

  testWidgets('fits a narrow phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      MonthPoster(
        rows: [for (var i = 0; i < 9; i++) _row('Category $i', 90000 - i)],
        onLog: () {},
      ),
      text: 2,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
