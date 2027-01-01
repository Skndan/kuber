import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/product/analytics/analytics_sink.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

class MixpanelSink implements AnalyticsSink {
  MixpanelSink(this._mixpanel);

  final Mixpanel? _mixpanel;

  /// Autocapture stays off: it would record on-screen amounts.
  static Future<MixpanelSink> start({
    required String token,
    required bool enabled,
  }) async {
    if (token.isEmpty) {
      AppLog.warn('analytics', 'mixpanel skipped (no token)');
      return MixpanelSink(null);
    }
    final mixpanel = await Mixpanel.init(
      token,
      trackAutomaticEvents: false,
      optOutTrackingDefault: !enabled,
    );
    if (enabled) {
      mixpanel.optInTracking();
    } else {
      mixpanel.optOutTracking();
    }
    AppLog.info('analytics', 'mixpanel ready enabled=$enabled');
    return MixpanelSink(mixpanel);
  }

  @override
  Future<void> track(String name, Map<String, Object> properties) async {
    final mixpanel = _mixpanel;
    if (mixpanel == null) {
      AppLog.warn('analytics', 'mixpanel skipped $name (no token)');
      return;
    }
    try {
      await mixpanel.track(name, properties: properties);
      AppLog.info('analytics', 'mixpanel ok $name');
    } catch (error) {
      AppLog.error('analytics', 'mixpanel failed $name: $error');
      rethrow;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    final mixpanel = _mixpanel;
    if (mixpanel == null) return;
    if (enabled) {
      mixpanel.optInTracking();
    } else {
      mixpanel.optOutTracking();
    }
    AppLog.debug('analytics', 'mixpanel tracking=$enabled');
  }
}
