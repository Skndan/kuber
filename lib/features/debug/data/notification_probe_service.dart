import 'package:kuber/features/debug/domain/notification_probe.dart';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class NotificationProbeService implements NotificationProbe {
  static const channel = MethodChannel('com.kuber.native/notification_probe');

  static bool isAvailableFor(String? flavor) => flavor == 'dev';
  static bool get isAvailable => isAvailableFor(appFlavor);

  @override
  Future<bool> isEnabled() async =>
      await channel.invokeMethod<bool>('isEnabled') ?? false;

  @override
  Future<void> openSettings() => channel.invokeMethod('openSettings');

  @override
  Future<List<ProbeApp>> getApps() async {
    final apps = await channel.invokeListMethod<Map>('getApps') ?? [];
    return [
      for (final app in apps)
        ProbeApp(app['packageName'], app['label'], app['enabled']),
    ];
  }

  @override
  Future<void> setAppEnabled(String packageName, bool enabled) =>
      channel.invokeMethod('setAppEnabled', {
        'packageName': packageName,
        'enabled': enabled,
      });

  @override
  Future<List<NotificationSample>> readSamples() async {
    final raw = await channel.invokeMethod<String>('readSamples') ?? '[]';
    return (jsonDecode(raw) as List)
        .map((e) => NotificationSample.fromJson(e as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  @override
  Future<void> clear() => channel.invokeMethod('clearSamples');

  @override
  Future<void> export() async {
    final path = await channel.invokeMethod<String>('exportPath');
    if (path == null) return;
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }
}
