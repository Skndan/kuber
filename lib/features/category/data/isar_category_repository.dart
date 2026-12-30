import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/category/domain/category_repository.dart';

class IsarCategoryRepository implements CategoryRepository {
  IsarCategoryRepository(this._db);

  final DatabaseService _db;

  QueryBuilder<Category, Category, QAfterSortBy> _forUser(int userId) =>
      _db.category.filter().user((q) => q.idEqualTo(userId)).sortByName();

  @override
  Stream<List<Category>> watchAll(int userId) =>
      _forUser(userId).watch(fireImmediately: true);

  @override
  Future<List<Category>> getAll(int userId) => _forUser(userId).findAll();

  @override
  Future<void> save(Category category, {required int userId}) =>
      saveAll([category], userId: userId);

  @override
  Future<void> saveAll(List<Category> categories, {required int userId}) =>
      _db.write(() async {
        final user = await _db.user.get(userId);
        for (final category in categories) {
          if (user != null) category.user.value = user;
          await _db.category.put(category);
          if (user != null) await category.user.save();
        }
      });
}
