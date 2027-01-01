import 'dart:async';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'support/fake_web_view.dart';

/// Lets any screen with a chart open in a test.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  InAppWebViewPlatform.instance = FakeWebViewPlatform();
  await testMain();
}
