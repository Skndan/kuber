import 'package:get_it/get_it.dart';
import 'package:kuber/view/account/account.viewmodel.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/category/category.viewmodel.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';

import 'core/network/connectivity.service.dart';

// Represents compile-time dependency injection
GetIt locator = GetIt.instance;

void setupLocator() {
  // API - Services
  // locator.registerLazySingleton(() => ExampleRepositoryImpl());

  // View model
  locator.registerFactory(() => QuestionViewModel());
  locator.registerFactory(() => ProfileViewModel());
  locator.registerFactory(() => HomeViewModel());
  locator.registerFactory(() => CategoryViewModel());
  locator.registerFactory(() => SplashViewModel());
  locator.registerFactory(() => AccountViewModel());
  locator.registerFactory(() => TransactionViewModel());
  locator.registerFactory(() => BudgetViewModel());

  locator.registerSingleton<ConnectivityService>(
    ConnectivityService(),
    dispose: (service) => service.dispose(),
  );

  // Dio
  // locator.registerFactory(() => NetworkManager());
}
