import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';

/// What one button on the home-screen widget shows.
typedef WidgetTileData =
    ({String emoji, String label, String amount, Color color});

/// How strongly a category's color fills its tile. Android's `values/cash_widget.xml`
/// uses the same value.
const widgetTileAlpha = 0.32;

/// The Android widget drawn in Flutter. Keep it in step with
/// `android/app/src/main/res/layout/cash_widget.xml`.
class HomeWidgetPreview extends StatelessWidget {
  const HomeWidgetPreview({super.key, required this.tiles});

  final List<WidgetTileData> tiles;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Preview of the home screen widget',
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: Container(
          height: 164,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 24,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Log cash',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final tile in tiles) ...[
                      Expanded(child: _Tile(tile)),
                      if (tile != tiles.last ||
                          tiles.length < maxWidgetShortcuts)
                        const SizedBox(width: 6),
                    ],
                    if (tiles.length < maxWidgetShortcuts)
                      Expanded(child: _AddTile(first: tiles.isEmpty)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.tile);

  final WidgetTileData tile;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: tile.color.withValues(alpha: widgetTileAlpha),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(tile.emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          tile.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelMedium?.copyWith(letterSpacing: 0),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tile.amount,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.first});

  final bool first;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_rounded, color: context.colors.onSurfaceVariant),
        const SizedBox(height: 4),
        Text(
          first ? 'Add your first shortcut' : 'Add',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelMedium?.copyWith(
            letterSpacing: 0,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
