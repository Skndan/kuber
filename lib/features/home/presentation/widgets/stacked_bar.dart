import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 6/1/2025 at 19:12.
class StackedBar extends StatelessWidget {
  final List<Color> colors;
  final List<double> values;

  const StackedBar({super.key, required this.colors, required this.values});

  @override
  Widget build(BuildContext context) {
    final total = values.fold(0.0, (sum, val) => sum + val);
    return Container(
      height: 32,
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.primary, width: 4),
      ),
      clipBehavior: Clip.hardEdge,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            for (int i = 0; i < values.length; i++)
              Expanded(
                flex: ((values[i] / total) * 1000).round(),
                // better granularity
                child: Container(color: colors[i]),
              ),
          ],
        ),
      ),
    );
  }
}
