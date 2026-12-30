import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/navigation/route_constant.dart';
import 'package:kuber/product/navigation/router_generator.dart';
import 'package:kuber/product/theme/material_theme.dart';
import 'package:kuber/view/debug/notification_probe_service.dart';
import 'package:kuber/view/debug/notification_probe_view.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  var samples = '[]';

  setUp(() {
    calls.clear();
    samples = jsonEncode([
      {
        'packageName': 'com.phonepe.app',
        'appLabel': 'PhonePe',
        'title': 'Payment successful',
        'text': 'Paid 50 to Shop',
        'postedAt': 1798600000000,
        'redacted': false,
      },
    ]);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      NotificationProbeService.channel,
      (call) async {
        calls.add(call);
        switch (call.method) {
          case 'isEnabled':
            return true;
          case 'getApps':
            return [
              {
                'packageName': 'com.phonepe.app',
                'label': 'PhonePe',
                'enabled': true,
              },
            ];
          case 'readSamples':
            return samples;
          case 'clearSamples':
            samples = '[]';
        }
        return null;
      },
    );
  });

  test('probe is available only on the dev flavor', () {
    expect(NotificationProbeService.isAvailableFor('dev'), isTrue);
    expect(NotificationProbeService.isAvailableFor('prod'), isFalse);
    expect(NotificationProbeService.isAvailableFor(null), isFalse);
  });

  test('route is not registered without the dev flavor', () {
    final route = RouterGenerator.instance.generateRoute(
      const RouteSettings(name: Routes.notificationProbe),
    );
    expect(route.settings.name, isNull);
  });

  testWidgets('lists and clears samples', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme().light(),
        home: const NotificationProbeView(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Paid 50 to Shop'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(calls.map((c) => c.method), contains('clearSamples'));
    expect(find.text('No notifications recorded yet'), findsOneWidget);
  });
}
