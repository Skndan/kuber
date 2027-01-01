import 'package:kuber/features/widget/domain/widget_shortcut.dart';

abstract interface class WidgetShortcutRepository {
  List<WidgetShortcut> load();
  Future<void> save(List<WidgetShortcut> shortcuts);
  Future<void> clear();

  /// Last tap, stored as `id|epochMs`. Empty when none.
  String get lastTap;
  Future<void> setLastTap(String value);
}
