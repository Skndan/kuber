import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/category/presentation/category_form.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';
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
}
