import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/splash.viewmodel.dart';

@GenerateMocks([
  LocalManager,
  RouterService,
  DatabaseService,
])
void main() {
  late SplashViewModel viewModel;
  late MockLocalManager mockLocalManager;
  late MockRouterService mockRouterService;
  late MockDatabaseService mockDatabaseService;

  setUp(() {
    mockLocalManager = MockLocalManager();
    mockRouterService = MockRouterService();
    mockDatabaseService = MockDatabaseService();

    viewModel = SplashViewModel();
    viewModel.localManager = mockLocalManager;
    viewModel.routerService = mockRouterService;
  });

  test('Initial state should be ViewState.idle', () {
    expect(viewModel.state, ViewState.idle);
  });

  test('init should check login status', () async {
    when(mockLocalManager.getBool(any)).thenReturn(false);
    
    viewModel.init();
    
    verify(mockLocalManager.getBool(any)).called(1);
    expect(viewModel.state, ViewState.idle);
  });
}