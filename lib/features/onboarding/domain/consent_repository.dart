abstract interface class ConsentRepository {
  Future<bool> analyticsEnabled();

  Future<void> setAnalyticsConsent(bool granted);
}
