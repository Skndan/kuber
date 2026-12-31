import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';

class NotificationReminderScheduler implements ReminderScheduler {
  NotificationReminderScheduler(this._notifications, this._consent);

  final NotificationService _notifications;
  final IConsentService _consent;

  @override
  Future<bool> requestPermission() => _consent.requestNotificationPermission();

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
  }) async {
    if (!await requestPermission()) return;
    await _notifications.scheduleDailyExpenseReminder(
      title: title,
      body: body,
      hour: time.hour,
      minute: time.minute,
    );
    await _notifications.showBasicNotification(
      title: "Your notification is set",
      body: "You will be prompted on ${time.timeOnly()} everyday🔥",
    );
  }

  @override
  Future<void> cancel() => _notifications.cancelExpenseReminder();
}
