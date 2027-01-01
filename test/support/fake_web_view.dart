import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Records pages opened in WebViews and scripts sent to them.
class FakeWebViewPlatform extends InAppWebViewPlatform {
  final pages = <String>[];
  final scripts = <String>[];

  /// The newest data sent to a chart.
  Map<String, dynamic> get lastData {
    const start = 'window.updateChartData(';
    final script = scripts.lastWhere((s) => s.startsWith(start));
    final json = script.substring(start.length, script.length - 2);
    return jsonDecode(json) as Map<String, dynamic>;
  }

  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _FakeWidget(params, this);
}

class _FakeWidget extends PlatformInAppWebViewWidget {
  _FakeWidget(super.params, this._platform) : super.implementation();

  final FakeWebViewPlatform _platform;

  @override
  Widget build(BuildContext context) => _FakePage(params, _platform);

  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) =>
      params.controllerFromPlatform!(controller) as T;

  @override
  void dispose() {}
}

class _FakePage extends StatefulWidget {
  const _FakePage(this.params, this.platform);

  final PlatformInAppWebViewWidgetCreationParams params;
  final FakeWebViewPlatform platform;

  @override
  State<_FakePage> createState() => _FakePageState();
}

class _FakePageState extends State<_FakePage> {
  @override
  void initState() {
    super.initState();
    final params = widget.params;
    widget.platform.pages.add(params.initialData!.data);
    final controller = params.controllerFromPlatform!(
      _FakeController(widget.platform),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      params.onWebViewCreated?.call(controller);
      params.onLoadStop?.call(controller, null);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class _FakeController extends PlatformInAppWebViewController {
  _FakeController(this._platform)
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 0),
      );

  final FakeWebViewPlatform _platform;

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    _platform.scripts.add(source);
  }

  @override
  void dispose({bool isKeepAlive = false}) {}
}
