import 'dart:convert';

import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_sanitizer.dart';
import 'package:kuber/product/analytics/analytics_sink.dart';
import 'package:kuber/product/analytics/ga4_sink.dart';
import 'package:kuber/product/analytics/mixpanel_sink.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _firstExpenseKey = 'analytics_first_expense';
const _queueKey = 'analytics_event_queue';

/// Sends the same privacy-safe events to Mixpanel and GA4.
class AnalyticsService {
  AnalyticsService({
    required List<AnalyticsSink> sinks,
    required Future<bool> Function() isEnabled,
    required Future<void> Function(bool granted) setConsent,
    SharedPreferences? prefs,
  }) : _sinks = sinks,
       _isEnabled = isEnabled,
       _setConsent = setConsent,
       _prefs = prefs;

  static AnalyticsService? _instance;

  static AnalyticsService get instance {
    final current = _instance;
    if (current == null) {
      throw StateError('AnalyticsService has not started');
    }
    return current;
  }

  static bool get isStarted => _instance != null;

  final List<AnalyticsSink> _sinks;
  final Future<bool> Function() _isEnabled;
  final Future<void> Function(bool granted) _setConsent;
  SharedPreferences? _prefs;

  String? _pendingExpenseSource;
  var _enabled = true;

  /// Builds the live service, applies consent, and flushes queued widget events.
  static Future<AnalyticsService> start({required String mixpanelToken}) async {
    final consent = ConsentService.instance;
    final enabled = await consent.hasConsent('analytics');
    final ga4 = Ga4Sink();
    await ga4.applyConsent(enabled: enabled);
    final mixpanel = await MixpanelSink.start(
      token: mixpanelToken,
      enabled: enabled,
    );
    final service = AnalyticsService(
      sinks: [mixpanel, ga4],
      isEnabled: () => consent.hasConsent('analytics'),
      setConsent: (granted) => consent.setConsent('analytics', granted),
    );
    await service.init();
    _instance = service;
    AppLog.info(
      'analytics',
      'start consent=$enabled mixpanel=${mixpanelToken.isEmpty ? 'skipped' : 'on'}',
    );
    return service;
  }

  /// Drops every event. Used by tests that do not care about analytics.
  factory AnalyticsService.silent() => AnalyticsService(
    sinks: const [],
    isEnabled: () async => false,
    setConsent: (_) async {},
  );

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _enabled = await _isEnabled();
    for (final sink in _sinks) {
      await sink.setEnabled(_enabled);
    }
    await flushQueue();
  }

  Future<void> setEnabled(bool enabled) async {
    await _setConsent(enabled);
    _enabled = enabled;
    for (final sink in _sinks) {
      await sink.setEnabled(enabled);
    }
    AppLog.debug('analytics', 'consent=$enabled');
  }

  void noteExpenseSource(String source) {
    _pendingExpenseSource = source;
  }

  String takeExpenseSource({String fallback = 'form'}) {
    final source = _pendingExpenseSource ?? fallback;
    _pendingExpenseSource = null;
    return source;
  }

  Future<void> track(
    String name, [
    Map<String, Object?> properties = const {},
  ]) async {
    if (!_enabled && !await _isEnabled()) {
      AppLog.warn('analytics', 'skip $name (consent off)');
      return;
    }
    _enabled = await _isEnabled();
    if (!_enabled) {
      AppLog.warn('analytics', 'skip $name (consent off)');
      return;
    }

    final clean = sanitizeAnalyticsEvent(name, properties);
    if (clean == null) {
      AppLog.warn('analytics', 'drop $name (not allowed)');
      return;
    }

    AppLog.info('analytics', 'send ${clean.name} ${clean.properties}');
    for (final sink in _sinks) {
      try {
        await sink.track(clean.name, clean.properties);
      } catch (error) {
        AppLog.error('analytics', 'sink failed ${clean.name}: $error');
      }
    }
  }

  /// Records an expense and, once per install, [AnalyticsEvent.firstExpense].
  Future<void> expenseAdded({required String source}) async {
    await track(AnalyticsEvent.expenseAdded, {'source': source});
    await _markFirstExpense(source);
  }

  Future<void> _markFirstExpense(String source) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    if (prefs.getBool(_firstExpenseKey) ?? false) return;
    await prefs.setBool(_firstExpenseKey, true);
    await track(AnalyticsEvent.firstExpense, {'source': source});
  }

  Future<void> flushQueue() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_queueKey) ?? const [];
    if (raw.isEmpty) return;
    await prefs.remove(_queueKey);
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        final name = decoded['name'] as String? ?? '';
        final props = Map<String, Object?>.from(
          decoded['properties'] as Map? ?? const {},
        );
        if (name == AnalyticsEvent.expenseAdded) {
          await expenseAdded(source: props['source'] as String? ?? 'widget');
        } else {
          await track(name, props);
        }
      } catch (error) {
        AppLog.error('analytics', 'queued event dropped: $error');
      }
    }
  }

  /// Used from the widget isolate, which may not host the analytics SDKs.
  static Future<void> enqueue(
    String name, [
    Map<String, Object?> properties = const {},
  ]) async {
    final clean = sanitizeAnalyticsEvent(name, properties);
    if (clean == null) {
      AppLog.warn('analytics', 'drop $name (not allowed)');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('consent_analytics') ?? true;
    if (!enabled) {
      AppLog.warn('analytics', 'skip $name (consent off)');
      return;
    }
    AppLog.info('analytics', 'queue ${clean.name} ${clean.properties}');
    final queue = [...?prefs.getStringList(_queueKey)];
    queue.add(jsonEncode({'name': clean.name, 'properties': clean.properties}));
    await prefs.setStringList(_queueKey, queue);
  }
}
