import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/category/category.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  test('CategoryViewModel exposes loadCategories', () {
    final model = CategoryViewModel();
    expect(model.loadCategories.running, isFalse);
    model.dispose();
  });
}
