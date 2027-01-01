import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';

class SubscriptionViewModel extends BaseModel {
  SubscriptionViewModel({
    required PurchasesRepository purchases,
    AnalyticsService? analytics,
  }) : _purchases = purchases,
       _analytics = analytics {
    load = bindCommand(Command0(() => guard(_load)));
    purchase = bindCommand(Command1((id) => guard(() => _purchase(id))));
    restore = bindCommand(Command0(() => guard(_restore)));
    _purchases.addCustomerInfoListener(_onCustomerInfo);
  }

  final PurchasesRepository _purchases;
  final AnalyticsService? _analytics;

  late final Command0<void> load;
  late final Command1<void, String> purchase;
  late final Command0<void> restore;

  List<StorePackage> packages = const [];
  bool isPro = false;

  Future<void> _load() async {
    packages = await _purchases.currentPackages();
    isPro = await _purchases.hasKuberPro();
  }

  Future<void> _purchase(String packageId) async {
    final outcome = await _purchases.purchase(packageId);
    if (outcome == PurchaseOutcome.failed) {
      throw Exception('Purchase failed');
    }
    if (outcome == PurchaseOutcome.purchased) {
      isPro = await _purchases.hasKuberPro();
      await _analytics?.track(AnalyticsEvent.supportPurchased, {
        'package_id': packageId,
      });
    }
  }

  Future<void> _restore() async {
    await _purchases.restore();
    isPro = await _purchases.hasKuberPro();
  }

  void _onCustomerInfo() {
    _purchases.hasKuberPro().then((value) {
      isPro = value;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _purchases.removeCustomerInfoListener(_onCustomerInfo);
    super.dispose();
  }
}
