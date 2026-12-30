import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

typedef CategoryInput = ({Category? existing, Map<String, dynamic> form});

class CategoryViewModel extends BaseModel {
  CategoryViewModel({
    required CategoryRepository categories,
    required SessionRepository session,
  }) : _categories = categories,
       _userId = session.userId {
    loadCategories = bindCommand(
      Command0(
        () => guard(() async {
          isEmpty = (await _categories.getAll(_userId)).isEmpty;
        }),
      ),
    );
    save = bindCommand(Command1((input) => guard(() => _save(input))));
  }

  final CategoryRepository _categories;
  final int _userId;
  late final Command0<void> loadCategories;
  late final Command1<void, CategoryInput> save;
  late final Stream<List<Category>> categories = _categories.watchAll(_userId);
  bool isEmpty = true;

  Future<void> _save(CategoryInput input) {
    final form = input.form;
    final category = input.existing ?? Category();
    if (input.existing != null) category.updatedAt = DateTime.now();
    category
      ..type = form['type'] as CategoryType
      ..color = form["color"] as int? ?? 0xFF000000
      ..icon = form["icon"] as String? ?? '🏠'
      ..name = form["name"] as String? ?? 'Unnamed';
    return _categories.save(category, userId: _userId);
  }
}
