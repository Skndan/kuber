import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/command/result.dart';

void main() {
  test('bindCommand notifies the model when the command runs', () async {
    final model = BaseModel();
    var notifications = 0;
    model.addListener(() => notifications++);

    final command = model.bindCommand(
      Command0<int>(() async => const Result.ok(1)),
    );

    await command.execute();

    expect(notifications, greaterThanOrEqualTo(2));
    expect(command.completed, isTrue);
    model.dispose();
  });

  test('disposing the model disposes its bound commands', () {
    final model = BaseModel();
    final command = model.bindCommand(
      Command0<int>(() async => const Result.ok(1)),
    );

    model.dispose();

    expect(() => command.addListener(() {}), throwsFlutterError);
  });

  test('BaseModel can be constructed with no connectivity plugin mocks', () {
    expect(BaseModel.new, returnsNormally);
  });
}
