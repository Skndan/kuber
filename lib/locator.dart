import 'package:get_it/get_it.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';

// Represents compile-time dependency injection
GetIt locator = GetIt.instance;

void setupLocator() {
  // API - Services
  // locator.registerLazySingleton(() => ExampleRepositoryImpl());

  // View models
  locator.registerFactory(() => QuestionViewModel());
  locator.registerFactory(() => ProfileViewModel());

  // Dio
  // locator.registerFactory(() => NetworkManager());
}
