import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/product/service/notification_action.dart';

void main() {
  test('Log Now opens quick add', () {
    expect(
      routeForReminderAction(buttonKey: 'NO', payload: const {}),
      Routes.transactionForm,
    );
  });

  test('tapping the reminder body opens quick add', () {
    expect(
      routeForReminderAction(buttonKey: '', payload: const {}),
      Routes.transactionForm,
    );
  });

  test('Done leaves the app where it is', () {
    expect(routeForReminderAction(buttonKey: 'YES', payload: const {}), isNull);
  });

  test('a payload route is used when the tap is not Done', () {
    expect(
      routeForReminderAction(
        buttonKey: '',
        payload: const {'route': Routes.budget},
      ),
      Routes.budget,
    );
  });
}
