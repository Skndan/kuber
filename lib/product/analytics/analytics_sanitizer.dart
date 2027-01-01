import 'package:kuber/product/analytics/analytics_event.dart';

final _money = RegExp(r'[₹$€£]|^\s*\d+([.,]\d+)?\s*$');

/// Drops unknown events and anything that could leak money or message text.
({String name, Map<String, Object> properties})? sanitizeAnalyticsEvent(
  String name,
  Map<String, Object?> properties,
) {
  if (!AnalyticsEvent.names.contains(name)) return null;

  final allowed = AnalyticsEvent.allowedKeys[name] ?? const <String>{};
  final clean = <String, Object>{};

  for (final entry in properties.entries) {
    final key = entry.key;
    if (AnalyticsEvent.forbiddenKeys.contains(key)) continue;
    if (!allowed.contains(key)) continue;
    final value = entry.value;
    if (value == null) continue;
    if (_looksLikeMoney(value)) continue;
    if (!_allowedValue(name, key, value)) continue;
    clean[key] =
        value is bool || value is num || value is String
            ? value
            : value.toString();
  }

  return (name: name, properties: clean);
}

bool _looksLikeMoney(Object value) {
  if (value is num) return true;
  if (value is! String) return false;
  return _money.hasMatch(value);
}

bool _allowedValue(String event, String key, Object value) {
  if (value is bool) {
    return event == AnalyticsEvent.onboardingCompleted;
  }
  if (value is! String || value.isEmpty) return false;

  return switch ((event, key)) {
    (AnalyticsEvent.expenseAdded, 'source') ||
    (
      AnalyticsEvent.firstExpense,
      'source',
    ) => AnalyticsEvent.expenseSources.contains(value),
    (AnalyticsEvent.budgetCreated, 'source') => AnalyticsEvent.budgetSources
        .contains(value),
    (AnalyticsEvent.budgetCreated, 'period') => AnalyticsEvent.budgetPeriods
        .contains(value),
    (AnalyticsEvent.onboardingStep, 'action') => AnalyticsEvent.stepActions
        .contains(value),
    (AnalyticsEvent.reminderOpened, 'action') => AnalyticsEvent.reminderActions
        .contains(value),
    (AnalyticsEvent.onboardingStep, 'step') => RegExp(
      r'^[A-Za-z][A-Za-z0-9_]*$',
    ).hasMatch(value),
    (AnalyticsEvent.supportPurchased, 'package_id') =>
      value.length <= 64 && !value.contains(' '),
    _ => false,
  };
}
