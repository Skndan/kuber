abstract interface class SettingsRepository {
  bool get appLock;
  Future<void> setAppLock(bool enabled);

  bool get budgetAlert;
  Future<void> setBudgetAlert(bool enabled);

  bool get reminderEnabled;
  Future<void> setReminderEnabled(bool enabled);

  /// Null until the user picks a time.
  DateTime? get reminderTime;
  Future<void> setReminderTime(DateTime time);

  int get reminderType;

  /// Day monthly budgets start. Unset storage reads as 1.
  int get monthStartDay;
  Future<void> setMonthStartDay(int day);
}
