import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/budget/domain/apply_month_cycle_use_case.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/product/analytics/analytics_service.dart';

class SettingsViewModel extends BaseModel {
  SettingsViewModel({
    required SettingsRepository settings,
    required AppLock lock,
    required ScheduleReminderUseCase scheduleReminder,
    required DeleteLocalDataUseCase deleteLocalData,
    required ApplyMonthCycleUseCase applyMonthCycle,
    required ConsentRepository consent,
    required AnalyticsService analytics,
  }) : _settings = settings,
       _lock = lock,
       _scheduleReminder = scheduleReminder,
       _deleteLocalData = deleteLocalData,
       _applyMonthCycle = applyMonthCycle,
       _consent = consent,
       _analytics = analytics {
    loadBiometrics = bindCommand(Command0(() => guard(_loadBiometrics)));
    setMonthStartDay = bindCommand(
      Command1((day) => guard(() => _applyMonthCycle(day))),
    );
    setAppLock = bindCommand(Command1((v) => guard(() => _setAppLock(v))));
    setReminderEnabled = bindCommand(
      Command1((v) => guard(() => _setReminderEnabled(v))),
    );
    setReminderTime = bindCommand(
      Command1((v) => guard(() => _scheduleReminder(v))),
    );
    sendTestReminder = bindCommand(
      Command0(() => guard(_scheduleReminder.sendTest)),
    );
    this.deleteLocalData = bindCommand(
      Command0(() => guard(_deleteLocalData.call)),
    );
    loadAnalytics = bindCommand(Command0(() => guard(_loadAnalytics)));
    setAnalyticsEnabled = bindCommand(
      Command1((enabled) => guard(() => _setAnalyticsEnabled(enabled))),
    );
  }

  final SettingsRepository _settings;
  final AppLock _lock;
  final ScheduleReminderUseCase _scheduleReminder;
  final DeleteLocalDataUseCase _deleteLocalData;
  final ApplyMonthCycleUseCase _applyMonthCycle;
  final ConsentRepository _consent;
  final AnalyticsService _analytics;
  late final Command0<void> loadBiometrics;
  late final Command1<void, int> setMonthStartDay;
  late final Command1<void, bool> setAppLock;
  bool biometricsAvailable = false;
  bool biometricsChecked = false;
  late final Command1<void, bool> setReminderEnabled;
  late final Command1<void, DateTime> setReminderTime;
  late final Command0<void> sendTestReminder;
  late final Command0<void> deleteLocalData;
  late final Command0<void> loadAnalytics;
  late final Command1<void, bool> setAnalyticsEnabled;
  bool analyticsEnabled = true;

  bool get appLock => _settings.appLock;
  bool get reminderEnabled => _settings.reminderEnabled;
  int get monthStartDay => _settings.monthStartDay;

  DateTime get reminderTime {
    final now = DateTime.now();
    return _settings.reminderTime ?? DateTime(now.year, now.month, now.day, 19);
  }

  Future<void> _loadBiometrics() async {
    biometricsAvailable = await _lock.canAuthenticate();
    biometricsChecked = true;
  }

  Future<void> _setAppLock(bool enabled) async {
    if (!enabled) {
      await _settings.setAppLock(false);
      return;
    }
    biometricsAvailable = await _lock.canAuthenticate();
    biometricsChecked = true;
    if (!biometricsAvailable) return;
    if (!await _lock.authenticate()) return;
    await _settings.setAppLock(true);
  }

  Future<void> _loadAnalytics() async {
    analyticsEnabled = await _consent.analyticsEnabled();
  }

  Future<void> _setAnalyticsEnabled(bool enabled) async {
    await _analytics.setEnabled(enabled);
    analyticsEnabled = enabled;
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    if (!enabled) {
      await _settings.setReminderEnabled(false);
      await _scheduleReminder.cancel();
      return;
    }
    await _scheduleReminder.enable();
  }
}
