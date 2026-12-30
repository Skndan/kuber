import 'package:kuber/product/db/schema/category.schema.dart';

abstract interface class CategoryRepository {
  Stream<List<Category>> watchAll(int userId);
  Future<List<Category>> getAll(int userId);
  Future<void> save(Category category, {required int userId});
  Future<void> saveAll(List<Category> categories, {required int userId});
}
