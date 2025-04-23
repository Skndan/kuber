import 'package:get_it/get_it.dart';
import 'package:kuber/view/category/category.viewmodel.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';
import 'package:kuber/view/splash.viewmodel.dart';

// Represents compile-time dependency injection
GetIt locator = GetIt.instance;

void setupLocator() {
  // API - Services
  // locator.registerLazySingleton(() => ExampleRepositoryImpl());

  // View model
  locator.registerLazySingleton<QuestionViewModel>(() => QuestionViewModel());
  locator.registerLazySingleton<ProfileViewModel>(() => ProfileViewModel());
  locator.registerLazySingleton<HomeViewModel>(() => HomeViewModel());
  locator.registerLazySingleton<CategoryViewModel>(() => CategoryViewModel());
  locator.registerLazySingleton<SplashViewModel>(() => SplashViewModel());
  // Dio
  // locator.registerFactory(() => NetworkManager());
}
