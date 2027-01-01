import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/domain/widget_shortcut_repository.dart';

/// Pushes pinned shortcuts to the Android home-screen widget.
class SyncHomeWidgetUseCase {
  SyncHomeWidgetUseCase({
    required WidgetShortcutRepository shortcuts,
    required CategoryRepository categories,
    required SessionRepository session,
    required HomeWidgetPublisher publisher,
  }) : _shortcuts = shortcuts,
       _categories = categories,
       _session = session,
       _publisher = publisher;

  final WidgetShortcutRepository _shortcuts;
  final CategoryRepository _categories;
  final SessionRepository _session;
  final HomeWidgetPublisher _publisher;

  /// [status] is a short note shown on the widget. [failed] marks it as a
  /// problem instead of a save.
  Future<void> call({String status = '', bool failed = false}) async {
    final loggedIn = _session.isLoggedIn;
    final items = loggedIn ? _shortcuts.load() : const <WidgetShortcut>[];
    final categories = {
      if (items.isNotEmpty)
        for (final category in await _categories.getAll(_session.userId))
          category.id: category,
    };
    await _publisher.save('ready', loggedIn ? '1' : '0');
    await _publisher.save('status', status);
    await _publisher.save('failed', failed ? '1' : '0');
    await _publisher.save('count', '${items.length}');
    await _publisher.save(
      'empty',
      loggedIn ? 'Add your first shortcut' : 'Finish setup in Kuber',
    );
    for (var i = 0; i < maxWidgetShortcuts; i++) {
      final shortcut = i < items.length ? items[i] : null;
      final category = categories[shortcut?.categoryId];
      await _publisher.save('slot${i}_id', shortcut?.id ?? '');
      await _publisher.save('slot${i}_label', shortcut?.label ?? '');
      await _publisher.save('slot${i}_emoji', category?.icon ?? '');
      await _publisher.save('slot${i}_color', '${category?.color ?? ''}');
      await _publisher.save(
        'slot${i}_amount',
        shortcut == null ? '' : _rupees(shortcut.amount),
      );
    }
    await _publisher.update();
  }

  static String _rupees(Money amount) => '₹${amount.toInput}';
}
