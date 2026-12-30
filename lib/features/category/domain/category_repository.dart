import 'package:kuber/product/db/schema/category.schema.dart';

class CategoryNotFoundException implements Exception {
  const CategoryNotFoundException(this.categoryId);
  final String categoryId;

  @override
  String toString() => 'Category $categoryId not found';
}

abstract interface class CategoryRepository {
  Stream<List<Category>> watchAll(String userId);
  Future<List<Category>> getAll(String userId);
  Future<void> save(Category category, {required String userId});
  Future<void> saveAll(List<Category> categories, {required String userId});
}
