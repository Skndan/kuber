import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/domain/reminder_content.dart';

abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
  });
  Future<void> cancel();
}

class ScheduleReminderUseCase {
  ScheduleReminderUseCase({
    required SettingsRepository settings,
    required UserRepository users,
    required SessionRepository session,
    required ReminderScheduler scheduler,
  }) : _settings = settings,
       _users = users,
       _session = session,
       _scheduler = scheduler;

  final SettingsRepository _settings;
  final UserRepository _users;
  final SessionRepository _session;
  final ReminderScheduler _scheduler;

  /// Asks to send notifications. Returns whether they are allowed.
  Future<bool> requestPermission() => _scheduler.requestPermission();

  /// Saves [time] and schedules a daily reminder suited to the user's persona.
  Future<void> call(DateTime time) async {
    await _settings.setReminderTime(time);
    if (_settings.reminderType == 2) return _scheduler.cancel();
    if (!await _scheduler.requestPermission()) {
      await _settings.setReminderEnabled(false);
      return;
    }

    final user = await _users.get(_session.userId);
    final content = NotificationModel().getNotificationContent(
      user?.personaType ?? '',
    );
    await _scheduler.scheduleDaily(
      time: time,
      title: content.title,
      body: content.body,
    );
    await _settings.setReminderEnabled(true);
  }

  Future<void> cancel() => _scheduler.cancel();
}
