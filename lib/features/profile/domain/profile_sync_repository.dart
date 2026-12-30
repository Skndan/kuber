/// The profile stored remotely for this device.
class RemoteProfile {
  const RemoteProfile({
    required this.suid,
    required this.budgetAlert,
    required this.reminderEnabled,
    this.reminderTime,
    this.persona,
    this.bottomNavMenus,
    this.dashboardWidgets,
  });

  final String suid;
  final bool budgetAlert;
  final bool reminderEnabled;
  final DateTime? reminderTime;
  final String? persona;
  final List<String>? bottomNavMenus;
  final List<String>? dashboardWidgets;
}

abstract interface class ProfileSyncRepository {
  /// Whether a remote profile exists for this device.
  Future<bool> hasRemoteProfile();
  Future<void> upsert(RemoteProfile profile);
}
