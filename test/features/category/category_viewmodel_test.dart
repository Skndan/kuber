import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late CategoryViewModel model;
  setUp(() async {
    f = await Fixture.create();
    model = CategoryViewModel(
      categories: f.categories,
      session: f.session,
      saveCategory: f.saveCategory,
    );
    addTearDown(model.dispose);
  });

  test('saving a category makes the list non-empty', () async {
    await model.loadCategories.execute();
    expect(model.isEmpty, isTrue);

    await model.save.execute((
      existing: null,
      form: {'name': 'Food', 'type': CategoryType.debit},
    ));
    await model.loadCategories.execute();
    expect(model.isEmpty, isFalse);
  });

  test('editing keeps createdAt', () async {
    final category =
        Category()
          ..name = 'Food'
          ..createdAt = DateTime(2024);
    await f.categories.save(category, userId: f.userId);

    await model.save.execute((
      existing: await f.category(category.id),
      form: {'name': 'Meals', 'type': CategoryType.debit},
    ));

    final saved = (await f.categories.getAll(f.userId)).single;
    expect(saved.name, 'Meals');
    expect(saved.createdAt, DateTime(2024));
  });
}
