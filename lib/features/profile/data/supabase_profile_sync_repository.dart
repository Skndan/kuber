import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:kuber/product/service/device.service.dart';
import 'package:kuber/features/profile/domain/profile_sync_repository.dart';

class SupabaseProfileSyncRepository implements ProfileSyncRepository {
  SupabaseProfileSyncRepository(
    this._client, {
    required Future<DeviceInfo> Function() device,
    required String appVersion,
  }) : _device = device,
       _appVersion = appVersion;

  final SupabaseClient _client;
  final Future<DeviceInfo> Function() _device;
  final String _appVersion;

  @override
  Future<bool> hasRemoteProfile() async {
    final device = await _device();
    final row =
        await _client
            .from('user')
            .select()
            .eq('deviceid', device.deviceId)
            .maybeSingle();
    return row != null;
  }

  @override
  Future<void> upsert(RemoteProfile profile) async {
    final device = await _device();
    final now = DateTime.now().toUtc().toIso8601String();
    await _client.from('user').upsert({
      'suid': profile.suid,
      'platform': device.platform,
      'deviceid': device.deviceId,
      'manufacturer': device.manufacturer,
      'model': device.model,
      'osversion': device.osVersion,
      'sdk': device.sdk,
      'appversion': _appVersion,
      'persona': profile.persona,
      'bottomnavmenus': profile.bottomNavMenus?.join(','),
      'dashboardwidgets': profile.dashboardWidgets?.join(','),
      'syncenabled': false,
      'budgetalert': profile.budgetAlert,
      'dailyalert': profile.reminderEnabled,
      'dailyalerttime': profile.reminderTime?.toIso8601String() ?? '',
      'currency': 'INR',
      'created_at': now,
      'updated_at': now,
    }, onConflict: 'suid');
  }
}
