import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';

/// Android provider class. The namespace stays `com.skndan.kuber` for both flavors.
const cashWidgetAndroidName = 'com.skndan.kuber.CashWidgetProvider';

class HomeWidgetPluginPublisher implements HomeWidgetPublisher {
  @override
  Future<void> save(String key, String value) =>
      HomeWidget.saveWidgetData<String>(key, value);

  @override
  Future<void> update() =>
      HomeWidget.updateWidget(qualifiedAndroidName: cashWidgetAndroidName);

  @override
  Future<WidgetPlacement> placement() async {
    try {
      if ((await HomeWidget.getInstalledWidgets()).isNotEmpty) {
        return WidgetPlacement.added;
      }
      return await HomeWidget.isRequestPinWidgetSupported() ?? false
          ? WidgetPlacement.canAdd
          : WidgetPlacement.manual;
    } on PlatformException {
      return WidgetPlacement.manual;
    }
  }

  @override
  Future<void> addToHome() =>
      HomeWidget.requestPinWidget(qualifiedAndroidName: cashWidgetAndroidName);
}
