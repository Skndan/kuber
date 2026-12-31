import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/env/prod_env.dart';

void main() {
  final env = ProdEnvironment();

  test('ProdEnvironment reports AppEnvType.prod', () {
    expect(env.appEnvType, AppEnvType.prod);
  });

  test('validate does not require dart-define values', () {
    expect(env.validate, returnsNormally);
  });
}
