/// A package from the current RevenueCat offering.
class StorePackage {
  const StorePackage({
    required this.id,
    required this.title,
    required this.priceString,
  });

  final String id;
  final String title;
  final String priceString;

  @override
  bool operator ==(Object other) =>
      other is StorePackage &&
      other.id == id &&
      other.title == title &&
      other.priceString == priceString;

  @override
  int get hashCode => Object.hash(id, title, priceString);
}

enum PurchaseOutcome { purchased, cancelled, failed }

/// Store purchases for Kuber Pro. Domain stays free of the Purchases SDK.
abstract interface class PurchasesRepository {
  Future<List<StorePackage>> currentPackages();

  Future<bool> hasKuberPro();

  Future<PurchaseOutcome> purchase(String packageId);

  Future<void> restore();

  void addCustomerInfoListener(void Function() listener);

  void removeCustomerInfoListener(void Function() listener);
}
