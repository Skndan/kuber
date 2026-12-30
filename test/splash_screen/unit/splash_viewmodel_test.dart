import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SplashViewModel viewModel;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  setUp(() => viewModel = SplashViewModel());

  tearDown(() async {
    await pumpEventQueue();
    viewModel.dispose();
  });

  test('Initial command is idle', () {
    expect(viewModel.loadLoginStatus.running, isFalse);
    expect(viewModel.loadLoginStatus.result, isNull);
  });

  test('init should check login status', () async {
    viewModel.init();
    await pumpEventQueue();
    expect(viewModel.loadLoginStatus.running, isFalse);
    expect(viewModel.loadLoginStatus.completed, isTrue);
  });
}
