import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';

/// Placeholder for the month line diagram. Replace the child of the container.
///
/// [story] carries the positions to draw, as fractions of the month:
/// `dipStartsAt`, `lowAt`, `findOutAt` and `couldSeeAt`.
class MonthDiagramSlot extends StatelessWidget {
  const MonthDiagramSlot({super.key, required this.story, required this.color});

  final MonthStory story;

  /// Readable on the card behind the slot.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Month diagram goes here',
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium?.copyWith(color: color),
      ),
    );
  }
}
