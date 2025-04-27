import 'package:drift/drift.dart';

import '../db.dart';
import '../tables/category.dart';

part 'category.dao.g.dart';

/// Created by Balaji Malathi on 4/23/2025 at 15:10.
@DriftAccessor(tables: [Category])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<int> insertCategory(CategoryCompanion newTask) =>
      into(category).insert(newTask);

  Future<List<CategoryData>> getAllCategory(int userId) =>
      (select(category)..where((t) => t.userId.equals(userId))).get();

  Stream<List<CategoryData>> watchAllCategory(int userId) =>
      (select(category)..where((t) => t.userId.equals(userId))).watch();

  Future deleteCategory(int id) =>
      (delete(category)..where((t) => t.id.equals(id))).go();

  Future<bool> updateCategory(CategoryCompanion categoryCompanion) {
    return update(category).replace(categoryCompanion);
  }
}
