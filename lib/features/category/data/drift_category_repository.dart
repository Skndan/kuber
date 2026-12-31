import 'package:drift/drift.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/mappers.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db);

  final AppDatabase _db;

  Selectable<Category> _forUser(String userId) => (_db.select(_db.categories)
        ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm(expression: t.name),
          (t) => OrderingTerm(expression: t.id),
        ]))
      .map((row) => row.toModel());

  @override
  Stream<List<Category>> watchAll(String userId) => _forUser(userId).watch();

  @override
  Future<List<Category>> getAll(String userId) => _forUser(userId).get();

  @override
  Future<void> save(Category category, {required String userId}) =>
      saveAll([category], userId: userId);

  @override
  Future<void> saveAll(List<Category> categories, {required String userId}) =>
      _db.transaction(() async {
        for (final category in categories) {
          await _db
              .into(_db.categories)
              .insertOnConflictUpdate(category.toRow(userId));
        }
      });
}
