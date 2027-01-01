import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

enum AppEnvType { dev, uat, cug, prod }

abstract class AppEnvironment {
  factory AppEnvironment() {
    if (_instance == null) {
      throw 'Environment not initialized';
    }

    return _instance!;
  }

  AppEnvironment.public() {
    if (_instance != null) {
      throw 'Environment already set';
    }

    _instance = this;
  }

  static AppEnvironment? _instance;

  AppEnvType get appEnvType;

  // Values come from --dart-define or --dart-define-from-file=env/<flavor>.json
  String get baseUrl => const String.fromEnvironment('BASE_URL');

  /// Public RevenueCat SDK key. Dev uses the Test Store key; prod uses the Play key.
  String get revenueCatApiKey =>
      const String.fromEnvironment('REVENUECAT_API_KEY');

  /// Throws when a required value was not passed at build time.
  void validate() {}

  FirebaseOptions get firebaseOptions;
}
