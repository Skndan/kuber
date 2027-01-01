import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/product/service/notification.service.dart';

class NotificationBudgetAlertNotifier implements BudgetAlertNotifier {
  NotificationBudgetAlertNotifier(this._notifications);

  final NotificationService _notifications;

  @override
  Future<void> show({required String title, required String body}) =>
      _notifications.showBudgetAlert(title: title, body: body);
}
