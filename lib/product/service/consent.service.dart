import 'package:kuber/product/service/notification.service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Created by Balaji Malathi on 4/20/2025 at 10:13.
abstract class IConsentService {
  Future<void> init();

  Future<bool> requestNotificationPermission();

  Future<void> requestStoragePermission();

  Future<bool> hasConsent(String type);

  Future<void> setConsent(String type, bool value);

  Future<Map<String, bool>> getAllConsents();
}

class ConsentService extends IConsentService {
  static final ConsentService instance = ConsentService._init();

  ConsentService._init() {
    SharedPreferences.getInstance().then((value) {
      _prefs = value;
    });
  }

  final Map<String, bool> _consents = {};
  late SharedPreferences _prefs;

  static const _keys = {
    "analytics": "consent_analytics",
    "notifications": "consent_notifications",
    "storage": "consent_storage",
  };

  @override
  Future<void> init() async {
    instance._prefs = await SharedPreferences.getInstance();
    for (var entry in _keys.entries) {
      _consents[entry.key] =
          instance._prefs.getBool(entry.value) ?? _defaultConsent(entry.key);
    }
  }

  @override
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    _setConsent("notifications", status.isGranted);
    if (status.isGranted) {
      await NotificationService.instance.initialize();
    }
    return status.isGranted;
  }

  @override
  Future<void> requestStoragePermission() async {
    final status = await Permission.storage.request();
    _setConsent("storage", status.isGranted);
  }

  @override
  Future<bool> hasConsent(String type) async {
    return _consents[type] ?? _defaultConsent(type);
  }

  void _setConsent(String type, bool value) {
    _consents[type] = value;
    _prefs.setBool(_keys[type]!, value);
  }

  @override
  Future<void> setConsent(String type, bool value) async {
    _setConsent(type, value);
  }

  static bool _defaultConsent(String type) => type == 'analytics';

  @override
  Future<Map<String, bool>> getAllConsents() async {
    final result = <String, bool>{};

    for (var entry in _keys.entries) {
      _consents[entry.key] =
          _prefs.getBool(entry.value) ?? _defaultConsent(entry.key);
    }

    for (var type in _keys.keys) {
      result[type] = _consents[type] ?? false;
    }
    return result;
  }
}
