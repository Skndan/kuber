import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  test('lists the user categories sorted by name', () async {
    await f.categories.save(Category()..name = 'Zoo', userId: f.userId);
    await f.categories.saveAll([Category()..name = 'Art'], userId: f.userId);
    await f.categories.save(Category()..name = 'Other', userId: 999);

    final all = await f.categories.getAll(f.userId);
    expect(all.map((c) => c.name), ['Art', 'Zoo']);
    expect(await f.categories.watchAll(f.userId).first, hasLength(2));
  });
}
