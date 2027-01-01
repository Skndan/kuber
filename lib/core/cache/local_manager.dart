import 'package:kuber/core/enums/pref.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [LocalManager] is used to handle the [SharedPreferences]
/// In order to use [SharedPreferences] we have to use like
///
/// ```dart
/// final SharedPreferences prefs = await SharedPreferences.getInstance();
/// await prefs.setInt('counter', 10);
/// ```
/// This can be annoying when we don't have to use await for the
/// methods, which use [SharedPreferences]
///
/// By initialized the [LocalManager] in the [runApp] method,
/// we can avoid using async and we can use like,
///
/// ``` dart
/// int counter = LocalManger.instance.getString("counter");
/// ```
///
/// This method will be handy when we are implementing the encrypting and
/// decrypting the values, we are willing to save in the [SharedPreferences]
///
class LocalManager {
  static final LocalManager instance = LocalManager._init();

  SharedPreferences? _preferences;

  LocalManager._init() {
    SharedPreferences.getInstance().then((value) {
      _preferences = value;
    });
  }

  static preferencesInit() async {
    instance._preferences = await SharedPreferences.getInstance();
  }

  /// Reads values that another isolate wrote.
  Future<void> reload() => _preferences!.reload();

  Future<void> clearAll() async {
    await _preferences!.clear();
  }

  Future<void> setString(Pref key, String value) async {
    await _preferences!.setString(key.toString(), value);
  }

  Future<void> setBool(Pref key, bool value) async {
    await _preferences!.setBool(key.toString(), value);
  }

  Future<void> setModel(Pref key, dynamic value) async {
    await _preferences!.setString(key.toString(), value.toString());
  }

  Future<void> setRetryCount(int value) async {
    await _preferences!.setInt(Pref.retryCount.toString(), value);
  }

  String getModel(Pref key) => _preferences!.getString(key.toString()) ?? '';

  String getString(Pref key) => _preferences!.getString(key.toString()) ?? '';

  String getString2(String key) => _preferences!.getString(key) ?? '';

  bool getBool(Pref key) => _preferences!.getBool(key.toString()) ?? false;

  Future<void> setInt(Pref key, int value) async {
    await _preferences!.setInt(key.toString(), value);
  }

  int getInt(Pref key) => _preferences!.getInt(key.toString()) ?? 0;

  Future<void> setDateTime(Pref key, DateTime value) async {
    await _preferences!.setString(key.toString(), value.toIso8601String());
  }

  DateTime getDateTime(Pref key) {
    final value = _preferences!.getString(key.toString());
    return value != null ? DateTime.parse(value) : DateTime.now();
  }

  DateTime getDateTime2(Pref key) {
    final value = _preferences!.getString(key.toString());
    final now = DateTime.now();
    return value != null ? DateTime.parse(value) : DateTime(now.year, now.month, now.day, 19, 0);
  }

  int getRetryCount() => _preferences!.getInt(Pref.retryCount.toString()) ?? 1;

  Future<void> dump() async {

    var prefs = await SharedPreferences.getInstance();

    final keys = prefs.getKeys();

    final prefsMap = <String, dynamic>{};
    for (String key in keys) {
      prefsMap[key] = prefs.get(key);
    }

    // print(prefsMap);
  }
}
