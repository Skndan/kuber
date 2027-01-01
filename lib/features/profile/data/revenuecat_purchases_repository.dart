import 'package:flutter/services.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

const kuberProEntitlement = 'kuber_pro';

class RevenueCatPurchasesRepository implements PurchasesRepository {
  final _packages = <String, Package>{};
  final _listeners = <void Function(), CustomerInfoUpdateListener>{};

  @override
  Future<List<StorePackage>> currentPackages() async {
    final offerings = await Purchases.getOfferings();
    final packages = offerings.current?.availablePackages ?? const <Package>[];
    _packages
      ..clear()
      ..addEntries(packages.map((pkg) => MapEntry(pkg.identifier, pkg)));
    return [
      for (final pkg in packages)
        StorePackage(
          id: pkg.identifier,
          title: pkg.storeProduct.title,
          priceString: pkg.storeProduct.priceString,
        ),
    ];
  }

  @override
  Future<bool> hasKuberPro() async {
    final info = await Purchases.getCustomerInfo();
    return info.entitlements.active.containsKey(kuberProEntitlement);
  }

  @override
  Future<PurchaseOutcome> purchase(String packageId) async {
    var package = _packages[packageId];
    if (package == null) {
      await currentPackages();
      package = _packages[packageId];
    }
    if (package == null) {
      throw Exception('Package $packageId is not available');
    }

    try {
      await Purchases.purchase(PurchaseParams.package(package));
      return PurchaseOutcome.purchased;
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      rethrow;
    }
  }

  @override
  Future<void> restore() async {
    await Purchases.restorePurchases();
  }

  @override
  void addCustomerInfoListener(void Function() listener) {
    void sdkListener(CustomerInfo _) => listener();
    _listeners[listener] = sdkListener;
    Purchases.addCustomerInfoUpdateListener(sdkListener);
  }

  @override
  void removeCustomerInfoListener(void Function() listener) {
    final sdkListener = _listeners.remove(listener);
    if (sdkListener != null) {
      Purchases.removeCustomerInfoUpdateListener(sdkListener);
    }
  }
}
