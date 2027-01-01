import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/product/service/fcm.service.dart';

class FakeFcmClient implements FcmClient {
  FakeFcmClient({this.token});

  String? token;
  final tokenRefresh = StreamController<String>.broadcast();
  final messages = StreamController<FcmNotification>.broadcast();
  final opened = StreamController<FcmNotification>.broadcast();
  FcmNotification? initialMessage;

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get onTokenRefresh => tokenRefresh.stream;

  @override
  Stream<FcmNotification> get onMessage => messages.stream;

  @override
  Stream<FcmNotification> get onMessageOpenedApp => opened.stream;

  @override
  Future<FcmNotification?> getInitialMessage() async => initialMessage;
}

void main() {
  late FakeFcmClient client;
  late List<String> stored;
  late List<FcmNotification> foreground;
  late List<FcmNotification> opened;
  late FcmService service;

  setUp(() {
    client = FakeFcmClient(token: 'token-1');
    stored = [];
    foreground = [];
    opened = [];
    service = FcmService(
      client: client,
      storeToken: (token) async => stored.add(token),
      onForeground: foreground.add,
      onOpened: opened.add,
    );
  });

  tearDown(() async {
    await service.dispose();
    await client.tokenRefresh.close();
    await client.messages.close();
    await client.opened.close();
  });

  test('start hands the current token to the store', () async {
    await service.start();
    expect(stored, ['token-1']);
  });

  test('a refreshed token is handed to the store', () async {
    await service.start();
    client.tokenRefresh.add('token-2');
    await Future<void>.delayed(Duration.zero);
    expect(stored, ['token-1', 'token-2']);
  });

  test('an empty token is not stored', () async {
    client.token = '';
    await service.start();
    expect(stored, isEmpty);
  });

  test('a missing token is not stored', () async {
    client.token = null;
    await service.start();
    expect(stored, isEmpty);
  });

  test('a foreground message is delivered to the listener', () async {
    await service.start();
    const message = FcmNotification(title: 'Budget', body: 'Limit reached');
    client.messages.add(message);
    await Future<void>.delayed(Duration.zero);
    expect(foreground, [message]);
  });

  test(
    'opening the app from a notification is delivered to the listener',
    () async {
      await service.start();
      const message = FcmNotification(title: 'Reminder', body: 'Log today');
      client.opened.add(message);
      await Future<void>.delayed(Duration.zero);
      expect(opened, [message]);
    },
  );

  test(
    'a notification that launched the app is delivered to the listener',
    () async {
      const message = FcmNotification(title: 'Campaign', body: 'Hello');
      client.initialMessage = message;
      await service.start();
      expect(opened, [message]);
    },
  );

  test('start is safe to call twice', () async {
    await service.start();
    await service.start();
    expect(stored, ['token-1']);
  });
}
