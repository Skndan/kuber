import 'dart:convert';

import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/domain/widget_shortcut_repository.dart';

class PrefsWidgetShortcutRepository implements WidgetShortcutRepository {
  PrefsWidgetShortcutRepository(this._prefs);

  final LocalManager _prefs;

  @override
  List<WidgetShortcut> load() {
    final raw = _prefs.getString(Pref.widgetShortcuts);
    if (raw.isEmpty) return const [];
    try {
      final json = jsonDecode(raw);
      if (json is! List) return const [];
      return [
        for (final item in json)
          if (item is Map)
            WidgetShortcut.fromJson(Map<String, dynamic>.from(item)),
      ].take(maxWidgetShortcuts).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(List<WidgetShortcut> shortcuts) => _prefs.setString(
    Pref.widgetShortcuts,
    jsonEncode([
      for (final shortcut in shortcuts.take(maxWidgetShortcuts))
        shortcut.toJson(),
    ]),
  );

  @override
  Future<void> clear() async {
    await _prefs.setString(Pref.widgetShortcuts, '');
    await _prefs.setString(Pref.widgetLastTap, '');
  }

  @override
  String get lastTap => _prefs.getString(Pref.widgetLastTap);

  @override
  Future<void> setLastTap(String value) =>
      _prefs.setString(Pref.widgetLastTap, value);
}
