import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/product/analytics/analytics_sink.dart';

class Ga4Sink implements AnalyticsSink {
  Ga4Sink([FirebaseAnalytics? analytics])
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  Future<void> applyConsent({required bool enabled}) async {
    await _analytics.setConsent(
      adStorageConsentGranted: false,
      adUserDataConsentGranted: false,
      adPersonalizationSignalsConsentGranted: false,
      analyticsStorageConsentGranted: enabled,
    );
    await _analytics.setAnalyticsCollectionEnabled(enabled);
    AppLog.debug('analytics', 'ga4 collection=$enabled');
  }

  @override
  Future<void> track(String name, Map<String, Object> properties) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: {
          for (final entry in properties.entries)
            entry.key:
                entry.value is bool
                    ? ((entry.value as bool) ? 1 : 0)
                    : entry.value,
        },
      );
      AppLog.info('analytics', 'ga4 ok $name');
    } catch (error) {
      AppLog.error('analytics', 'ga4 failed $name: $error');
      rethrow;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) => applyConsent(enabled: enabled);
}
