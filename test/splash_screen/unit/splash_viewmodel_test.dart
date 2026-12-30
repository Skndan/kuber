import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/locator.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late SplashViewModel viewModel;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => <String>['wifi'],
    );
    binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
    setupLocator();
    await LocalManager.preferencesInit();
  });

  setUp(() => viewModel = locator<SplashViewModel>());

  tearDown(() async {
    await pumpEventQueue();
    viewModel.dispose();
  });

  test('Initial state should be ViewState.idle', () {
    expect(viewModel.state, ViewState.idle);
  });

  test('init should check login status', () {
    viewModel.init();
    expect(viewModel.state, ViewState.idle);
  });
}
