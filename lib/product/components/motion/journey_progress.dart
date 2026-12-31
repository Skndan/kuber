import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

const journeyChapters = ['You', 'Tracking', 'Slips', 'Plan', 'Setup'];

class JourneyProgress extends StatefulWidget {
  const JourneyProgress({
    super.key,
    required this.chapter,
    required this.progress,
  });

  final int chapter;
  final double progress;

  @override
  State<JourneyProgress> createState() => _JourneyProgressState();
}

class _JourneyProgressState extends State<JourneyProgress> {
  double get _fill {
    final index = widget.chapter.clamp(0, journeyChapters.length - 1);
    return ((index + widget.progress.clamp(0, 1)) / journeyChapters.length)
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.chapter.clamp(0, journeyChapters.length - 1);
    final fill = _fill;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          journeyChapters[index],
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: fill),
            duration:
                reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder:
                (context, value, _) =>
                    LinearProgressIndicator(value: value, minHeight: 6),
          ),
        ),
      ],
    );
  }
}
