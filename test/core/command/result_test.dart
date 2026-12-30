import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/result.dart';

void main() {
  test('ok holds the value', () {
    const result = Result<int>.ok(7);
    expect(result, isA<Ok<int>>());
    expect((result as Ok<int>).value, 7);
  });

  test('error holds the exception', () {
    final exception = Exception('nope');
    final result = Result<int>.error(exception);
    expect(result, isA<Error<int>>());
    expect((result as Error<int>).error, exception);
  });
}
