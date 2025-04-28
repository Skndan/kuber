
import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 4/28/2025 at 16:23.
class WidgetStack extends StatelessWidget {
  final List<Widget> stackedWidgets;
  final double itemSize;
  final double overlap;
  final int maxVisible;
  final Widget Function(int surplus, BuildContext context) buildInfoWidget;
  final List<double>? positions;

  const WidgetStack({
    super.key,
    required this.stackedWidgets,
    this.itemSize = 36,
    this.overlap = 20,
    this.maxVisible = 4,
    required this.buildInfoWidget,
    this.positions,
  });

  @override
  Widget build(BuildContext context) {
    final visibleItems = stackedWidgets.take(maxVisible).toList();
    final surplus = stackedWidgets.length - maxVisible;
    final hasOverflow = surplus > 0;

    return SizedBox(
      width: _calculateTotalWidth(),
      height: itemSize,
      child: Stack(
        children: [
          ...visibleItems.asMap().entries.map((entry) {
            final index = entry.key;
            final widget = entry.value;
            final position = positions != null && index < positions!.length
                ? positions![index]
                : index * (itemSize - overlap);

            return Positioned(
              left: position,
              child: SizedBox(
                width: itemSize,
                height: itemSize,
                child: widget,
              ),
            );
          }).toList(),
          if (hasOverflow)
            Positioned(
              left: (maxVisible - 1) * (itemSize - overlap),
              child: SizedBox(
                width: itemSize,
                height: itemSize,
                child: buildInfoWidget(surplus, context),
              ),
            ),
        ],
      ),
    );
  }

  double _calculateTotalWidth() {
    final visibleCount = stackedWidgets.length > maxVisible
        ? maxVisible
        : stackedWidgets.length;
    return itemSize + (visibleCount - 1) * (itemSize - overlap);
  }
}
