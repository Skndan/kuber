import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/router/app_router.dart';
import 'package:kuber/app/router/routes.dart';

void main() {
  test('logged in user at root goes home', () {
    expect(sessionRedirect(isLoggedIn: true, location: '/'), '/home');
  });

  test('logged in user stays on a tab', () {
    expect(sessionRedirect(isLoggedIn: true, location: '/budget'), isNull);
  });

  test('logged out user at home goes to root', () {
    expect(sessionRedirect(isLoggedIn: false, location: '/home'), '/');
  });

  test('logged out user may open onboarding', () {
    expect(sessionRedirect(isLoggedIn: false, location: '/question'), isNull);
  });

  test('onboarding continues after the session is marked logged in', () {
    expect(
      sessionRedirect(isLoggedIn: true, location: Routes.questionCategories),
      isNull,
    );
  });
}
