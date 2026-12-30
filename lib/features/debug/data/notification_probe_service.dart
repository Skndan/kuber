import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class NotificationSample {
  const NotificationSample({
    required this.appLabel,
    required this.title,
    required this.text,
    required this.postedAt,
    required this.redacted,
  });

  factory NotificationSample.fromJson(Map<String, dynamic> json) =>
      NotificationSample(
        appLabel: json['appLabel'] as String,
        title: json['title'] as String,
        text: json['text'] as String,
        postedAt: DateTime.fromMillisecondsSinceEpoch(json['postedAt'] as int),
        redacted: json['redacted'] as bool,
      );

  final String appLabel;
  final String title;
  final String text;
  final DateTime postedAt;
  final bool redacted;
}

class ProbeApp {
  const ProbeApp(this.packageName, this.label, this.enabled);

  final String packageName;
  final String label;
  final bool enabled;
}

class NotificationProbeService {
  static const channel = MethodChannel('com.kuber.native/notification_probe');

  static bool isAvailableFor(String? flavor) => flavor == 'dev';
  static bool get isAvailable => isAvailableFor(appFlavor);

  Future<bool> isEnabled() async =>
      await channel.invokeMethod<bool>('isEnabled') ?? false;

  Future<void> openSettings() => channel.invokeMethod('openSettings');

  Future<List<ProbeApp>> getApps() async {
    final apps = await channel.invokeListMethod<Map>('getApps') ?? [];
    return [
      for (final app in apps)
        ProbeApp(app['packageName'], app['label'], app['enabled']),
    ];
  }

  Future<void> setAppEnabled(String packageName, bool enabled) =>
      channel.invokeMethod('setAppEnabled', {
        'packageName': packageName,
        'enabled': enabled,
      });

  Future<List<NotificationSample>> readSamples() async {
    final raw = await channel.invokeMethod<String>('readSamples') ?? '[]';
    return (jsonDecode(raw) as List)
        .map((e) => NotificationSample.fromJson(e as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  Future<void> clear() => channel.invokeMethod('clearSamples');

  Future<void> export() async {
    final path = await channel.invokeMethod<String>('exportPath');
    if (path == null) return;
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }
}
