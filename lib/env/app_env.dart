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

  String get supabaseUrl => const String.fromEnvironment('SUPABASE_URL');

  String get supabaseAnonKey =>
      const String.fromEnvironment('SUPABASE_ANON_KEY');

  String get supaWebClientId =>
      const String.fromEnvironment('SUPABASE_WEB_CLIENT_ID');

  /// Throws when a required value was not passed at build time.
  void validate() {
    final missing = {
      'SUPABASE_URL': supabaseUrl,
      'SUPABASE_ANON_KEY': supabaseAnonKey,
      'SUPABASE_WEB_CLIENT_ID': supaWebClientId,
    }.entries.where((e) => e.value.isEmpty).map((e) => e.key);
    if (missing.isNotEmpty) {
      throw StateError(
        'Missing ${missing.join(', ')}. '
        'Pass --dart-define-from-file=env/${appEnvType.name}.json',
      );
    }
  }

  FirebaseOptions get firebaseOptions;
}
