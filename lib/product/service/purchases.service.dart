import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Configures the RevenueCat SDK once at launch.
class PurchasesService {
  const PurchasesService();

  Future<void> configure(String apiKey) async {
    if (apiKey.isEmpty) return;
    if (kDebugMode) {
      await Purchases.setLogLevel(LogLevel.debug);
    }
    await Purchases.configure(PurchasesConfiguration(apiKey));
  }
}
