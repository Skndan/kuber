abstract interface class ConsentRepository {
  Future<void> setAnalyticsConsent(bool granted);
}
