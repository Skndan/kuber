import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';

class ConsentRepositoryImpl implements ConsentRepository {
  ConsentRepositoryImpl(this._service);

  final IConsentService _service;

  @override
  Future<bool> analyticsEnabled() => _service.hasConsent('analytics');

  @override
  Future<void> setAnalyticsConsent(bool granted) =>
      _service.setConsent('analytics', granted);
}
