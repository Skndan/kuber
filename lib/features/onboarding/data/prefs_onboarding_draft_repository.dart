import 'dart:convert';

import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';

class PrefsOnboardingDraftRepository implements OnboardingDraftRepository {
  PrefsOnboardingDraftRepository(this._prefs);

  final LocalManager _prefs;

  @override
  OnboardingDraft load() {
    final raw = _prefs.getString(Pref.onboardingDraft);
    if (raw.isEmpty) return OnboardingDraft();
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return OnboardingDraft();
      return OnboardingDraft.fromJson(Map<String, dynamic>.from(json));
    } catch (_) {
      return OnboardingDraft();
    }
  }

  @override
  Future<void> save(OnboardingDraft draft) =>
      _prefs.setString(Pref.onboardingDraft, jsonEncode(draft.toJson()));

  @override
  Future<void> clear() => _prefs.setString(Pref.onboardingDraft, '');
}
