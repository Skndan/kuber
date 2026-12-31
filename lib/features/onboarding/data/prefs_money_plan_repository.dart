import 'dart:convert';

import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/money_plan_repository.dart';

class PrefsMoneyPlanRepository implements MoneyPlanRepository {
  PrefsMoneyPlanRepository(this._prefs);

  final LocalManager _prefs;

  @override
  MoneyPlan? load() {
    final raw = _prefs.getString(Pref.moneyPlan);
    if (raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      return moneyPlanFromJson(Map<String, dynamic>.from(json));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(MoneyPlan plan) =>
      _prefs.setString(Pref.moneyPlan, jsonEncode(moneyPlanToJson(plan)));

  @override
  Future<void> clear() => _prefs.setString(Pref.moneyPlan, '');
}
