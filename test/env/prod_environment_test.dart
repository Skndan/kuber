import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/env/prod_env.dart';

void main() {
  final env = ProdEnvironment();

  test('ProdEnvironment reports AppEnvType.prod', () {
    expect(env.appEnvType, AppEnvType.prod);
  });

  test('validate passes only when dart-define values are given', () {
    if (const bool.hasEnvironment('SUPABASE_URL')) {
      expect(env.supabaseUrl, startsWith('https://'));
      expect(env.validate, returnsNormally);
    } else {
      expect(env.supabaseUrl, isEmpty);
      expect(env.validate, throwsStateError);
    }
  });
}
