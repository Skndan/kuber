import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationReminderScheduler implements ReminderScheduler {
  NotificationReminderScheduler(this._notifications, this._consent);

  final NotificationService _notifications;
  final IConsentService _consent;

  @override
  Future<bool> requestPermission() => _consent.requestNotificationPermission();

  @override
  Future<bool> hasPermission() async {
    if (await Permission.notification.isGranted) return true;
    return _consent.hasConsent('notifications');
  }

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
    bool confirm = true,
  }) async {
    if (confirm) {
      if (!await requestPermission()) return;
      await _requestExactAlarm();
    } else if (!await hasPermission()) {
      return;
    } else {
      await _notifications.initialize();
    }
    await _notifications.scheduleDailyExpenseReminder(
      title: title,
      body: body,
      hour: time.hour,
      minute: time.minute,
    );
    if (!confirm) return;
    await _notifications.showBasicNotification(
      title: "Your notification is set",
      body: "You will be prompted on ${time.timeOnly()} everyday🔥",
    );
  }

  @override
  Future<void> showNow({required String title, required String body}) async {
    if (!await requestPermission()) return;
    await _notifications.showExpenseReminder(title: title, body: body);
  }

  @override
  Future<void> cancel() => _notifications.cancelExpenseReminder();

  Future<void> _requestExactAlarm() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final status = await Permission.scheduleExactAlarm.status;
    if (status.isGranted) return;
    await Permission.scheduleExactAlarm.request();
  }
}
