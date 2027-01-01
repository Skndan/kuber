import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/category/presentation/category_form.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';
import 'package:kuber/features/category/presentation/emoji_search.dart';
import 'package:kuber/features/category/presentation/widgets/emoji_picker_section.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:provider/provider.dart';

import '../../support/fixture.dart';
import '../../support/form_app.dart';

void main() {
  Future<Fixture> openForm(WidgetTester tester) async {
    final f = (await tester.runAsync(Fixture.create))!;
    final model = CategoryViewModel(
      categories: f.categories,
      session: f.session,
      saveCategory: f.saveCategory,
    );
    addTearDown(model.dispose);
    await pumpForm(
      tester,
      ChangeNotifierProvider.value(
        value: model,
        child: const CategoryFormWidget(),
      ),
    );
    return f;
  }

  Finder inPicker(String text) => find.descendant(
    of: find.byType(EmojiPickerSection),
    matching: find.text(text),
  );

  Finder searchField() => find.descendant(
    of: find.byType(EmojiPickerSection),
    matching: find.byType(TextField),
  );

  testWidgets('an empty category is not saved', (tester) async {
    final f = await openForm(tester);
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(await tester.runAsync(() => f.categories.getAll(f.userId)), isEmpty);
  });

  testWidgets('saving a category stores the name and type', (tester) async {
    final f = await openForm(tester);
    await tester.enterText(find.byType(TextField).first, 'Snacks');
    await tester.tap(find.byType(FormBuilderDropdown<CategoryType>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Expense').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(() => f.categories.getAll(f.userId)))!
              .isNotEmpty,
    );
    await settleToast(tester);
    final categories =
        (await tester.runAsync(() => f.categories.getAll(f.userId)))!;
    expect(categories, hasLength(1));
    expect(categories.single.name, 'Snacks');
    expect(categories.single.type, CategoryType.debit);
  });

  testWidgets('saving a category stores the selected emoji', (tester) async {
    final f = await openForm(tester);
    await tester.enterText(find.byType(TextField).first, 'Pizza');
    await tester.tap(find.byType(FormBuilderDropdown<CategoryType>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Expense').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(inPicker('🍇'));
    await tester.tap(inPicker('🍇'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await waitFor(
      tester,
      () async =>
          (await tester.runAsync(
            () => f.categories.getAll(f.userId),
          ))!.isNotEmpty,
    );
    await settleToast(tester);
    final categories =
        (await tester.runAsync(() => f.categories.getAll(f.userId)))!;
    expect(categories, hasLength(1));
    expect(categories.single.icon, '🍇');
  });

  testWidgets('searching filters the grid in place', (tester) async {
    await openForm(tester);
    await tester.enterText(searchField(), 'rocket');
    await tester.pumpAndSettle();
    expect(inPicker('🚀'), findsOneWidget);
    expect(inPicker('🍇'), findsNothing);

    await tester.enterText(searchField(), 'zzzz');
    await tester.pumpAndSettle();
    expect(inPicker('No emoji for “zzzz”'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(inPicker('🍇'), findsOneWidget);
  });

  testWidgets('switching section swaps the emojis and ends a search', (
    tester,
  ) async {
    await openForm(tester);
    await tester.enterText(searchField(), 'pizza');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Nature'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(searchField()).controller!.text, isEmpty);
    expect(inPicker('Nature'), findsOneWidget);
    expect(inPicker('🐵'), findsOneWidget);
    expect(inPicker('🍇'), findsNothing);
  });

  testWidgets('the category name suggests matching emojis', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byType(TextField).first, 'Rent');
    await tester.pumpAndSettle();
    expect(inPicker('Goes with “Rent”'), findsOneWidget);
    await tester.tap(inPicker('🏠'));
    await tester.pumpAndSettle();
    // The preview tile now shows it next to the suggestion.
    expect(inPicker('🏠'), findsNWidgets(2));
  });

  testWidgets('search stays at the top of a phone screen while typing', (
    tester,
  ) async {
    await openForm(tester);
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    final page = find.byType(CustomScrollView);

    await tester.scrollUntilVisible(
      searchField(),
      200,
      scrollable:
          find.descendant(of: page, matching: find.byType(Scrollable)).first,
    );
    for (final query in ['c', 'rocket', 'zzzz']) {
      await tester.enterText(searchField(), query);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(searchField()).dy - tester.getTopLeft(page).dy,
        moreOrLessEquals(12, epsilon: 4),
        reason: 'after typing "$query"',
      );
    }
  });

  test('budget words and plurals find a fitting emoji', () {
    final search = EmojiSearch(categoryIconEmojis);
    const expected = {
      'Rent': '🏠',
      'Salary': '💰',
      'Groceries': '🛒',
      'Petrol': '⛽',
      'Insurance': '🛡️',
      'Bills': '🧾',
      'Car': '🚗',
      'Haircut': '✂️',
      'Pizza': '🍕',
      'Gym': '🏋️',
    };
    for (final MapEntry(key: name, value: emoji) in expected.entries) {
      expect(search.suggest(name).first, emoji, reason: name);
    }
    expect(search.find('red heart'), contains('❤️'));
    expect(search.suggest(''), isEmpty);
  });
}
