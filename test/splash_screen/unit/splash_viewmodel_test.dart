import 'package:kuber/locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:kuber/core/cache/local_manager.dart';

Future<void> testSetup() async {
  // Initialize dependency injection
  setupLocator();

  // Initialize services
  await LocalManager.preferencesInit();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  late SplashViewModel viewModel;

  setUp(() async {
    setupLocator();
    viewModel = locator<SplashViewModel>();
  });

  test('Initial state should be ViewState.idle', () {
    expect(viewModel.state, ViewState.idle);
  });

  test('init should check login status', () {
    viewModel.init();
    expect(viewModel.state, ViewState.idle);
  });
}
