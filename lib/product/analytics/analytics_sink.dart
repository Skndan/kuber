/// One analytics backend. [AnalyticsService] fans the same event to every sink.
abstract interface class AnalyticsSink {
  Future<void> track(String name, Map<String, Object> properties);

  Future<void> setEnabled(bool enabled);
}
