import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/features/profile/presentation/menu/subscription_view.dart';
import 'package:kuber/features/profile/presentation/subscription_viewmodel.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/theme/material_theme.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

class FakePurchases implements PurchasesRepository {
  FakePurchases({this.packages = const []});

  List<StorePackage> packages;

  @override
  Future<List<StorePackage>> currentPackages() async => packages;

  @override
  Future<bool> hasKuberPro() async => false;

  @override
  Future<PurchaseOutcome> purchase(String packageId) async =>
      PurchaseOutcome.purchased;

  @override
  Future<void> restore() async {}

  @override
  void addCustomerInfoListener(void Function() listener) {}

  @override
  void removeCustomerInfoListener(void Function() listener) {}
}

void main() {
  testWidgets('Kuber Pro plans lay out with the app button theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final purchases = FakePurchases(
      packages: const [
        StorePackage(id: r'$rc_annual', title: 'Yearly', priceString: '₹499'),
        StorePackage(
          id: r'$rc_lifetime',
          title: 'Lifetime',
          priceString: '₹1,499',
        ),
      ],
    );
    final model = SubscriptionViewModel(purchases: purchases);
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: Provider<AnalyticsService>.value(
          value: AnalyticsService.silent(),
          child: MaterialApp(
            theme: MaterialTheme().light(),
            home: ChangeNotifierProvider.value(
              value: model,
              child: const SubscriptionView(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('Lifetime'), findsOneWidget);
    expect(find.text('Buy'), findsNWidgets(2));
  });
}
