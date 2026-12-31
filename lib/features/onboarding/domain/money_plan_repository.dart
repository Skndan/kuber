import 'package:kuber/features/onboarding/domain/money_plan.dart';

abstract interface class MoneyPlanRepository {
  MoneyPlan? load();
  Future<void> save(MoneyPlan plan);
  Future<void> clear();
}
