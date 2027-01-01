import 'package:kuber/app/router/routes.dart';

/// Where a reminder tap should go. Done stays put; Log Now and the body
/// open quick add, unless the payload names another route.
String? routeForReminderAction({
  required String buttonKey,
  required Map<String, String?> payload,
}) {
  if (buttonKey == 'YES') return null;
  final route = payload['route'];
  if (route != null && route.isNotEmpty) return route;
  return Routes.transactionForm;
}
