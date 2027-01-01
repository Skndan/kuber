import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/analytics/analytics_sink.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecordingSink implements AnalyticsSink {
  final events = <({String name, Map<String, Object> properties})>[];
  bool enabled = true;

  @override
  Future<void> setEnabled(bool enabled) async {
    this.enabled = enabled;
  }

  @override
  Future<void> track(String name, Map<String, Object> properties) async {
    events.add((name: name, properties: Map<String, Object>.from(properties)));
  }
}

void main() {
  late RecordingSink mixpanel;
  late RecordingSink ga4;
  late AnalyticsService analytics;
  var enabled = true;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    mixpanel = RecordingSink();
    ga4 = RecordingSink();
    enabled = true;
    analytics = AnalyticsService(
      sinks: [mixpanel, ga4],
      isEnabled: () async => enabled,
      setConsent: (value) async => enabled = value,
    );
    await analytics.init();
  });

  test('forbidden keys never reach a sink', () async {
    await analytics.track(AnalyticsEvent.expenseAdded, {
      'source': 'form',
      'amount': 240,
      'merchant': 'Chai Point',
      'account': 'Cash',
      'accountName': 'HDFC',
      'message': 'Paid ₹240',
      'description': 'lunch',
      'note': 'secret',
      'name': 'Balaji',
      'body': 'raw sms',
      'text': 'notification',
      'price': '₹499',
    });

    expect(mixpanel.events, hasLength(1));
    expect(mixpanel.events.single.properties, {'source': 'form'});
    expect(ga4.events.single.properties, mixpanel.events.single.properties);
  });

  test('unknown events are dropped', () async {
    await analytics.track('screen_view', {'screen': 'home'});
    expect(mixpanel.events, isEmpty);
    expect(ga4.events, isEmpty);
  });

  test('opt-out sends nothing to Mixpanel or GA4', () async {
    await analytics.setEnabled(false);
    await analytics.track(AnalyticsEvent.supportScreenViewed);
    expect(mixpanel.events, isEmpty);
    expect(ga4.events, isEmpty);
    expect(mixpanel.enabled, isFalse);
    expect(ga4.enabled, isFalse);
  });

  test('both sinks receive the same sanitized payload when enabled', () async {
    await analytics.track(AnalyticsEvent.budgetCreated, {
      'period': 'monthly',
      'source': 'form',
      'amount': '₹8,000',
    });

    expect(mixpanel.events, hasLength(1));
    expect(ga4.events, hasLength(1));
    expect(mixpanel.events.single.name, AnalyticsEvent.budgetCreated);
    expect(ga4.events.single.name, mixpanel.events.single.name);
    expect(mixpanel.events.single.properties, {
      'period': 'monthly',
      'source': 'form',
    });
    expect(ga4.events.single.properties, mixpanel.events.single.properties);
  });

  test('money-looking values are stripped', () async {
    await analytics.track(AnalyticsEvent.expenseAdded, {'source': '₹240'});
    expect(mixpanel.events.single.properties, isEmpty);
  });
}
