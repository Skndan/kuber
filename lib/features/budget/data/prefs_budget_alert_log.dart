import 'dart:convert';

import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';

class PrefsBudgetAlertLog implements BudgetAlertLog {
  PrefsBudgetAlertLog(this._prefs);

  final LocalManager _prefs;

  @override
  Set<String> get sent {
    final raw = _prefs.getString(Pref.budgetAlertsSent);
    if (raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! List) return {};
    return {for (final item in decoded) item.toString()};
  }

  @override
  Future<void> replace(Set<String> keys) =>
      _prefs.setString(Pref.budgetAlertsSent, jsonEncode(keys.toList()));
}
