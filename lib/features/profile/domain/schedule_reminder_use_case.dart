import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/domain/reminder_content.dart';

abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<bool> hasPermission();
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
    bool confirm = true,
  });
  Future<void> showNow({required String title, required String body});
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

    await _schedule(time, confirm: true);
    await _settings.setReminderEnabled(true);
  }

  /// Turns reminders on at the saved time, or 7 PM when none is saved.
  Future<void> enable() => call(_savedTime());

  /// Puts the daily alarm back after a reboot or process death.
  Future<void> restore() async {
    if (!_settings.reminderEnabled) return;
    if (_settings.reminderType == 2) return _scheduler.cancel();
    if (!await _scheduler.hasPermission()) return;
    await _schedule(_savedTime(), confirm: false);
  }

  /// Shows the same reminder the daily alarm would send.
  Future<bool> sendTest() async {
    if (!await _scheduler.requestPermission()) return false;
    final content = await _content();
    await _scheduler.showNow(title: content.title, body: content.body);
    return true;
  }

  Future<void> cancel() => _scheduler.cancel();

  DateTime _savedTime() {
    final saved = _settings.reminderTime;
    if (saved != null) return saved;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 19);
  }

  Future<void> _schedule(DateTime time, {required bool confirm}) async {
    final content = await _content();
    await _scheduler.scheduleDaily(
      time: time,
      title: content.title,
      body: content.body,
      confirm: confirm,
    );
  }

  Future<NotificationContent> _content() async {
    final user = await _users.get(_session.userId);
    return NotificationModel().getNotificationContent(user?.personaType ?? '');
  }
}
