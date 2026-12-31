import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  final LocalManager _prefs;

  @override
  bool get appLock => _prefs.getBool(Pref.securityEnabled);

  @override
  Future<void> setAppLock(bool enabled) =>
      _prefs.setBool(Pref.securityEnabled, enabled);

  @override
  bool get budgetAlert => _prefs.getBool(Pref.budgetAlert);

  @override
  Future<void> setBudgetAlert(bool enabled) =>
      _prefs.setBool(Pref.budgetAlert, enabled);

  @override
  bool get reminderEnabled => _prefs.getBool(Pref.reminderEnabled);

  @override
  Future<void> setReminderEnabled(bool enabled) =>
      _prefs.setBool(Pref.reminderEnabled, enabled);

  @override
  DateTime? get reminderTime =>
      DateTime.tryParse(_prefs.getString(Pref.reminderTime));

  @override
  Future<void> setReminderTime(DateTime time) =>
      _prefs.setDateTime(Pref.reminderTime, time);

  @override
  int get reminderType {
    final type = _prefs.getInt(Pref.reminderType);
    return type == 0 ? 1 : type;
  }

  @override
  int get monthStartDay {
    final day = _prefs.getInt(Pref.monthStartDay);
    return clampMonthStartDay(day == 0 ? 1 : day);
  }

  @override
  Future<void> setMonthStartDay(int day) =>
      _prefs.setInt(Pref.monthStartDay, clampMonthStartDay(day));
}
