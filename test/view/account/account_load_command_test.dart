import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/account/account.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  test('AccountViewModel exposes loadAccounts', () {
    final model = AccountViewModel();
    expect(model.loadAccounts.running, isFalse);
    model.dispose();
  });
}
