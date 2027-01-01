import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/features/profile/presentation/subscription_viewmodel.dart';

class FakePurchases implements PurchasesRepository {
  FakePurchases({this.packages = const [], this.pro = false});

  List<StorePackage> packages;
  bool pro;
  PurchaseOutcome purchaseOutcome = PurchaseOutcome.purchased;
  Object? loadError;
  Object? purchaseError;
  Object? restoreError;
  final purchasedIds = <String>[];
  int restoreCalls = 0;
  void Function()? _onChanged;

  @override
  Future<List<StorePackage>> currentPackages() async {
    final error = loadError;
    if (error != null) throw error;
    return packages;
  }

  @override
  Future<bool> hasKuberPro() async => pro;

  @override
  Future<PurchaseOutcome> purchase(String packageId) async {
    purchasedIds.add(packageId);
    final error = purchaseError;
    if (error != null) throw error;
    if (purchaseOutcome == PurchaseOutcome.purchased) {
      pro = true;
      _onChanged?.call();
    }
    return purchaseOutcome;
  }

  @override
  Future<void> restore() async {
    restoreCalls++;
    final error = restoreError;
    if (error != null) throw error;
    pro = true;
    _onChanged?.call();
  }

  @override
  void addCustomerInfoListener(void Function() listener) {
    _onChanged = listener;
  }

  @override
  void removeCustomerInfoListener(void Function() listener) {
    if (_onChanged == listener) _onChanged = null;
  }
}

const _yearly = StorePackage(
  id: r'$rc_annual',
  title: 'Yearly',
  priceString: '₹499',
);

const _lifetime = StorePackage(
  id: r'$rc_lifetime',
  title: 'Lifetime',
  priceString: '₹1,499',
);

void main() {
  late FakePurchases purchases;
  late SubscriptionViewModel model;

  setUp(() {
    purchases = FakePurchases(packages: const [_yearly, _lifetime]);
    model = SubscriptionViewModel(purchases: purchases);
  });

  tearDown(() => model.dispose());

  test('load fills current offering packages and free status', () async {
    await model.load.execute();

    expect(model.load.completed, isTrue);
    expect(model.packages, [_yearly, _lifetime]);
    expect(model.isPro, isFalse);
  });

  test('cancelled purchase stays free and is not an error', () async {
    purchases.purchaseOutcome = PurchaseOutcome.cancelled;
    await model.load.execute();

    await model.purchase.execute(_yearly.id);

    expect(model.purchase.completed, isTrue);
    expect(model.purchase.error, isFalse);
    expect(model.isPro, isFalse);
    expect(purchases.purchasedIds, [_yearly.id]);
  });

  test('failed purchase reports an error and stays free', () async {
    purchases.purchaseError = Exception('store unavailable');
    await model.load.execute();

    await model.purchase.execute(_yearly.id);

    expect(model.purchase.error, isTrue);
    expect(model.isPro, isFalse);
  });

  test('successful purchase marks kuber_pro active', () async {
    await model.load.execute();

    await model.purchase.execute(_lifetime.id);

    expect(model.purchase.completed, isTrue);
    expect(model.isPro, isTrue);
  });

  test('restore re-grants kuber_pro', () async {
    await model.load.execute();
    expect(model.isPro, isFalse);

    await model.restore.execute();

    expect(model.restore.completed, isTrue);
    expect(purchases.restoreCalls, 1);
    expect(model.isPro, isTrue);
  });
}
