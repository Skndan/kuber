import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

class CategoryCollectionViewModel extends BaseModel {
  CategoryCollectionViewModel({
    required CategoryRepository categories,
    required SessionRepository session,
  }) {
    save = bindCommand(
      Command1(
        (selected) =>
            guard(() => categories.saveAll(selected, userId: session.userId)),
      ),
    );
  }

  late final Command1<void, List<Category>> save;
}
