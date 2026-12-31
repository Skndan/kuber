import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

const journeyChapters = ['You', 'Tracking', 'Slips', 'Plan', 'Setup'];

class JourneyProgress extends StatelessWidget {
  const JourneyProgress({
    super.key,
    required this.chapter,
    required this.progress,
  });

  final int chapter;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final index = chapter.clamp(0, journeyChapters.length - 1);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          journeyChapters[index],
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < journeyChapters.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      end:
                          i < index
                              ? 1
                              : i == index
                              ? progress.clamp(0.0, 1.0)
                              : 0,
                    ),
                    duration:
                        reduceMotion(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder:
                        (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                          backgroundColor: colors.surfaceContainerHighest,
                          color: colors.primaryContainer,
                        ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
