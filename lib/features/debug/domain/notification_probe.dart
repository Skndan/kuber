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

abstract interface class NotificationProbe {
  Future<bool> isEnabled();
  Future<void> openSettings();
  Future<List<ProbeApp>> getApps();
  Future<void> setAppEnabled(String packageName, bool enabled);
  Future<List<NotificationSample>> readSamples();
  Future<void> clear();
  Future<void> export();
}
