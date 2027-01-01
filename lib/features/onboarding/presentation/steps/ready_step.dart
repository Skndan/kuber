import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/widgets/home_block.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/confetti.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/motion/reveal.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// Celebrates the end of onboarding, then shows what the user set up.
class ReadyStep extends StatelessWidget {
  const ReadyStep({
    super.key,
    required this.budget,
    this.budgetTitle = 'Monthly budget',
    required this.expense,
    required this.dailyAverage,
    required this.accountName,
    required this.reminder,
    required this.categories,
    required this.onOpen,
  });

  static const _duration = Duration(milliseconds: 2600);

  /// The headline lands, the phone taps and the confetti fires together.
  static const _landsAt = 0.24;

  final Money? budget;
  final String budgetTitle;
  final FirstExpense? expense;
  final Money? dailyAverage;

  /// Where [expense] was paid from.
  final String? accountName;
  final ({int hour, int minute})? reminder;
  final List<Category> categories;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final remaining =
        budget == null ? null : budget! - (expense?.amount ?? Money.zero);
    return Confetti(
      delay: _duration * _landsAt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Reveal(
              duration: _duration,
              hapticAt: _landsAt,
              builder:
                  (context, timeline) => SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _hero(context, timeline),
                        const SizedBox(height: 12),
                        _rise(
                          timeline,
                          0.34,
                          HomeBlock(
                            remaining: remaining,
                            spentToday: expense?.amount,
                            dailyAverage: dailyAverage,
                            count: timeline.between(0.42, 0.8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final (i, row) in _recap(context).indexed)
                          _rise(timeline, 0.56 + i * 0.09, row),
                      ],
                    ),
                  ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onOpen, child: const Text('Open Kuber')),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, RevealTimeline timeline) {
    final card = context.saffron;
    final pop = timeline.between(_landsAt - 0.04, 0.56, Curves.elasticOut);
    return ScaleTransition(
      scale: timeline
          .between(0, 0.2, Curves.easeOutBack)
          .drive(Tween(begin: 0.9, end: 1)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: card.background,
          child: Stack(
            children: [
              Positioned.fill(child: _SunRays(color: card.foreground)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: PosterHeadline(
                        timeline: timeline,
                        landsAt: _landsAt,
                        lead: 'Your plan is ready',
                        lines:
                            expense == null
                                ? const ["You're", 'all set!']
                                : const ['Day 1', 'done!'],
                        color: card.foreground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: RotationTransition(
                        turns: pop.drive(Tween(begin: -0.15, end: 0)),
                        child: ScaleTransition(
                          scale: pop,
                          child: const SizedBox.square(
                            dimension: _SunRays.centreSize,
                            child: FittedBox(child: Text('🎉')),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fades in while springing up into place.
  Widget _rise(RevealTimeline timeline, double from, Widget child) =>
      timeline.fade(
        from,
        from + 0.08,
        SlideTransition(
          position: timeline
              .between(from, from + 0.2, Curves.easeOutBack)
              .drive(Tween(begin: const Offset(0, 0.35), end: Offset.zero)),
          child: child,
        ),
      );

  List<Widget> _recap(BuildContext context) {
    final category =
        categories.where((c) => c.name == expense?.category).firstOrNull;
    return [
      if (budget case final budget?)
        _RecapRow(
          emoji: '🎯',
          title: budgetTitle,
          value: budget.toWholeAmount,
        ),
      if (expense case final expense?)
        _RecapRow(
          emoji: category?.icon ?? '•',
          title: expense.category,
          subtitle: accountName,
          value: expense.amount.toWholeAmount,
        ),
      if (reminder case final time?)
        _RecapRow(
          emoji: '🔔',
          title: 'Daily reminder',
          value: TimeOfDay(
            hour: time.hour,
            minute: time.minute,
          ).format(context),
        ),
    ];
  }
}

/// Rays turning slowly behind the emoji at the right of the hero card.
class _SunRays extends StatefulWidget {
  const _SunRays({required this.color});

  static const centreSize = 72.0;

  final Color color;

  @override
  State<_SunRays> createState() => _SunRaysState();
}

class _SunRaysState extends State<_SunRays>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SunRaysPainter(_turn, widget.color.withValues(alpha: 0.08)),
    ),
  );
}

class _SunRaysPainter extends CustomPainter {
  _SunRaysPainter(this.turn, this.color) : super(repaint: turn);

  static const _rays = 12;

  final Animation<double> turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const slice = 2 * math.pi / _rays;
    final bounds = Rect.fromCircle(
      center: Offset(
        size.width - 20 - _SunRays.centreSize / 2,
        size.height / 2,
      ),
      radius: size.width + size.height,
    );
    final paint = Paint()..color = color;
    for (var i = 0; i < _rays; i++) {
      canvas.drawArc(
        bounds,
        turn.value * 2 * math.pi + i * slice,
        slice / 2,
        true,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SunRaysPainter oldDelegate) => oldDelegate.color != color;
}

/// One thing the user set up.
class _RecapRow extends StatelessWidget {
  const _RecapRow({
    required this.emoji,
    required this.title,
    required this.value,
    this.subtitle,
  });

  final String emoji;
  final String title;
  final String? subtitle;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 20),
            textScaler: TextScaler.noScaling,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.bodyLarge),
              if (subtitle case final subtitle?)
                Text(
                  subtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
