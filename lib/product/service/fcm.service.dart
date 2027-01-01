import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/product/service/notification.service.dart';

class FcmNotification {
  const FcmNotification({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, String> data;

  @override
  bool operator ==(Object other) =>
      other is FcmNotification &&
      other.title == title &&
      other.body == body &&
      mapEquals(other.data, data);

  @override
  int get hashCode => Object.hash(title, body, Object.hashAll(data.entries));
}

abstract class FcmClient {
  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Stream<FcmNotification> get onMessage;

  Stream<FcmNotification> get onMessageOpenedApp;

  Future<FcmNotification?> getInitialMessage();
}

class FirebaseFcmClient implements FcmClient {
  FirebaseFcmClient({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<String?> getToken() async {
    if (!kIsWeb && Platform.isIOS) {
      final apns = await _messaging.getAPNSToken();
      if (apns == null) return null;
    }
    return _messaging.getToken();
  }

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<FcmNotification> get onMessage =>
      FirebaseMessaging.onMessage.map(_fromRemote);

  @override
  Stream<FcmNotification> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp.map(_fromRemote);

  @override
  Future<FcmNotification?> getInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _fromRemote(message);
  }

  FcmNotification _fromRemote(RemoteMessage message) => FcmNotification(
    title: message.notification?.title,
    body: message.notification?.body,
    data: {
      for (final entry in message.data.entries) entry.key: '${entry.value}',
    },
  );
}

/// Hands a freshly issued FCM token to storage.
Future<void> storeFcmToken(String token) async {
  // TODO: persist this FCM token and register it with the backend
  // (PUT /v1/devices with fcmToken and platform) so campaigns can reach
  // this device. Also refresh the stored value from onTokenRefresh.
}

class FcmService {
  FcmService({
    required FcmClient client,
    required Future<void> Function(String token) storeToken,
    void Function(FcmNotification message)? onForeground,
    void Function(FcmNotification message)? onOpened,
  }) : _client = client,
       _storeToken = storeToken,
       _onForeground = onForeground,
       _onOpened = onOpened;

  static final FcmService instance = FcmService(
    client: FirebaseFcmClient(),
    storeToken: storeFcmToken,
    onForeground: _showForegroundNotification,
    onOpened: _logOpened,
  );

  final FcmClient _client;
  final Future<void> Function(String token) _storeToken;
  final void Function(FcmNotification message)? _onForeground;
  final void Function(FcmNotification message)? _onOpened;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  var _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;

    _subscriptions.addAll([
      _client.onTokenRefresh.listen(_keepToken),
      _client.onMessage.listen((message) {
        _onForeground?.call(message);
      }),
      _client.onMessageOpenedApp.listen((message) {
        _onOpened?.call(message);
      }),
    ]);

    try {
      await _keepToken(await _client.getToken());
    } catch (error) {
      AppLog.error('fcm', 'token failed: $error');
    }

    try {
      final initial = await _client.getInitialMessage();
      if (initial != null) _onOpened?.call(initial);
    } catch (error) {
      AppLog.error('fcm', 'launch message failed: $error');
    }
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    _started = false;
  }

  Future<void> _keepToken(String? token) async {
    if (token == null || token.isEmpty) return;
    await _storeToken(token);
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (error) {
    AppLog.error('fcm', 'background Firebase init failed: $error');
  }
  AppLog.debug('fcm', 'background message: ${message.messageId}');
}

Future<void> _showForegroundNotification(FcmNotification message) async {
  // iOS presents the system banner once presentation options are set.
  if (!kIsWeb && Platform.isIOS) return;

  final title = message.title;
  final body = message.body;
  if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
    return;
  }
  try {
    await NotificationService.instance.showBasicNotification(
      title: title ?? 'Kuber',
      body: body ?? '',
      payload: message.data.isEmpty ? null : message.data,
    );
  } catch (error) {
    AppLog.error('fcm', 'foreground notification failed: $error');
  }
}

void _logOpened(FcmNotification message) {
  AppLog.debug('fcm', 'opened: ${message.title ?? message.data}');
}
