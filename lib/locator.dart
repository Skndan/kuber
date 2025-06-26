import 'package:get_it/get_it.dart';
import 'package:kuber/view/account/account.viewmodel.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/category/category.viewmodel.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.viewmodel.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:kuber/view/consent/consent.service.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/view/consent/sms.service.dart';
import 'package:kuber/product/db/supabase.dart';

import 'core/network/connectivity.service.dart';

// Represents compile-time dependency injection
GetIt locator = GetIt.instance;

void setupLocator() {
  // Services
  locator.registerLazySingleton(() => ConsentService.instance);
  locator.registerLazySingleton(() => LocalManager.instance);
  locator.registerLazySingleton(() => DatabaseService.instance);
  locator.registerLazySingleton(() => NotificationService.instance);
  locator.registerLazySingleton(() => SMSService.instance);
  locator.registerLazySingleton(() => SupabaseService.instance);
  locator.registerLazySingleton(() => ConnectivityService());

  // View models
  locator.registerFactory(() => QuestionViewModel());
  locator.registerFactory(() => ProfileViewModel());
  locator.registerFactory(() => HomeViewModel());
  locator.registerFactory(() => CategoryViewModel());
  locator.registerFactory(() => SplashViewModel());
  locator.registerFactory(() => AccountViewModel());
  locator.registerFactory(() => TransactionViewModel());
  locator.registerFactory(() => BudgetViewModel());
  locator.registerFactory(() => CardViewModel());
}
