import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/home/widget/card.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  test('CardViewModel exposes loadCard', () {
    final model = CardViewModel();
    expect(model.loadCard.running, isFalse);
    model.dispose();
  });
}
