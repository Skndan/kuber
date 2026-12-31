import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/budget/domain/apply_month_cycle_use_case.dart';

class SettingsViewModel extends BaseModel {
  SettingsViewModel({
    required SettingsRepository settings,
    required AuthRepository auth,
    required ScheduleReminderUseCase scheduleReminder,
    required DeleteLocalDataUseCase deleteLocalData,
    required ApplyMonthCycleUseCase applyMonthCycle,
  }) : _settings = settings,
       _auth = auth,
       _scheduleReminder = scheduleReminder,
       _deleteLocalData = deleteLocalData,
       _applyMonthCycle = applyMonthCycle {
    setMonthStartDay = bindCommand(
      Command1((day) => guard(() => _applyMonthCycle(day))),
    );
    setAppLock = bindCommand(
      Command1((v) => guard(() => _settings.setAppLock(v))),
    );
    setReminderEnabled = bindCommand(
      Command1((v) => guard(() => _setReminderEnabled(v))),
    );
    setReminderTime = bindCommand(
      Command1((v) => guard(() => _scheduleReminder(v))),
    );
    this.deleteLocalData = bindCommand(
      Command0(() => guard(_deleteLocalData.call)),
    );
    deleteAccount = bindCommand(Command0(() => guard(_auth.deleteRemoteData)));
  }

  final SettingsRepository _settings;
  final AuthRepository _auth;
  final ScheduleReminderUseCase _scheduleReminder;
  final DeleteLocalDataUseCase _deleteLocalData;
  final ApplyMonthCycleUseCase _applyMonthCycle;
  late final Command1<void, int> setMonthStartDay;
  late final Command1<void, bool> setAppLock;
  late final Command1<void, bool> setReminderEnabled;
  late final Command1<void, DateTime> setReminderTime;
  late final Command0<void> deleteLocalData;
  late final Command0<void> deleteAccount;

  bool get appLock => _settings.appLock;
  bool get reminderEnabled => _settings.reminderEnabled;
  int get monthStartDay => _settings.monthStartDay;

  DateTime get reminderTime {
    final now = DateTime.now();
    return _settings.reminderTime ?? DateTime(now.year, now.month, now.day, 19);
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    await _settings.setReminderEnabled(enabled);
    if (!enabled) await _scheduleReminder.cancel();
  }
}
