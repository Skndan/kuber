import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';

abstract interface class OnboardingDraftRepository {
  OnboardingDraft load();
  Future<void> save(OnboardingDraft draft);
  Future<void> clear();
}
