import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/presentation/plan_insights.dart';
import 'package:kuber/features/onboarding/presentation/widgets/big_number.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/motion/reveal.dart';

/// The budget counts up, the plan drops in as chips, and a tap explains one.
class PlanStep extends StatefulWidget {
  const PlanStep({super.key, required this.plan, required this.onStart});

  final MoneyPlan plan;
  final VoidCallback onStart;

  @override
  State<PlanStep> createState() => _PlanStepState();
}

class _PlanStepState extends State<PlanStep> {
  static const _countedAt = 0.38;
  static const _fallTime = 0.28;
  static const _fallGap = 0.08;

  final _insightKey = GlobalKey();
  var _selected = 0;
  var _hint = true;

  double _fallsAt(int index) => _countedAt + index * _fallGap;

  /// [Curves.bounceOut] first touches the ground at 1 / 2.75 of its run.
  double _landsAt(int index) => _fallsAt(index) + _fallTime / 2.75;

  void _select(int index, RevealTimeline timeline) {
    timeline.finish();
    setState(() {
      _selected = index;
      _hint = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final insight = _insightKey.currentContext;
      if (!mounted || insight == null) return;
      Scrollable.ensureVisible(
        insight,
        duration:
            reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final insights = planInsights(widget.plan);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Reveal(
            duration: const Duration(milliseconds: 2600),
            hapticAt: _landsAt(insights.length - 1),
            builder:
                (context, timeline) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _hero(context, timeline, insights),
                      const SizedBox(height: 12),
                      _insight(context, timeline, insights[_selected]),
                    ],
                  ),
                ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: widget.onStart,
          child: const Text('Start my plan'),
        ),
      ],
    );
  }

  Widget _hero(
    BuildContext context,
    RevealTimeline timeline,
    List<PlanInsight> insights,
  ) {
    final card = context.saffron;
    final budget = widget.plan.monthlyBudget;
    final count = timeline.between(0.06, _countedAt);

    return PosterCard(
      color: card.background,
      children: [
        PosterLead(
          timeline: timeline,
          text: 'Your personal plan',
          color: card.foreground,
        ),
        const SizedBox(height: 4),
        AnimatedBuilder(
          animation: count,
          builder:
              (context, _) => BigNumber(
                text:
                    Money.rupees(
                      (budget.rupees * count.value).round(),
                    ).toWholeAmount,
                widest: budget.toWholeAmount,
                semanticsLabel: budget.toWholeAmount,
                style: posterStyle(context, card.foreground),
              ),
        ),
        Text(
          'to spend a month',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: card.foreground,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final (i, insight) in insights.indexed)
              _fallingChip(context, timeline, i, insight),
          ],
        ),
        _tapHint(context, timeline, card.foreground),
      ],
    );
  }

  Widget _tapHint(BuildContext context, RevealTimeline timeline, Color color) {
    final hint =
        _hint
            ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: timeline.fade(
                0.92,
                1,
                Text(
                  '👆 Tap a chip',
                  style: context.textTheme.bodyLarge?.copyWith(color: color),
                ),
              ),
            )
            : const SizedBox(width: double.infinity);
    // AnimatedSize throws when its duration is zero.
    if (reduceMotion(context)) return hint;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      child: hint,
    );
  }

  /// Drops in from above, bounces, and comes to rest at a slight angle.
  Widget _fallingChip(
    BuildContext context,
    RevealTimeline timeline,
    int index,
    PlanInsight insight,
  ) {
    final start = _fallsAt(index);
    final fall = timeline.between(start, start + _fallTime, Curves.bounceOut);
    final spin = index.isEven ? -0.25 : 0.25;

    return timeline.fade(
      start,
      start + 0.04,
      AnimatedBuilder(
        animation: fall,
        builder: (context, child) {
          final left = 1 - fall.value;
          return Transform.translate(
            offset: Offset(0, -200 * left),
            child: Transform.rotate(angle: spin * left, child: child),
          );
        },
        child: _chip(context, timeline, index, insight),
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    RevealTimeline timeline,
    int index,
    PlanInsight insight,
  ) {
    const turns = [-0.007, 0.006, -0.005, 0.007, -0.006];
    final selected = index == _selected;
    final color = selected ? context.lime.foreground : context.colors.onSurface;
    final duration =
        reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 260);

    return Semantics(
      button: true,
      selected: selected,
      child: PressableScale(
        onTap: () => _select(index, timeline),
        child: AnimatedRotation(
          turns: selected ? 0 : turns[index % turns.length],
          duration: duration,
          curve: Curves.easeOutBack,
          child: AnimatedScale(
            scale: selected ? 1.04 : 1,
            alignment: Alignment.centerLeft,
            duration: duration,
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: duration,
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
              decoration: BoxDecoration(
                color:
                    selected ? context.lime.background : context.colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      insight.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      insight.chip,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Pops each time another chip is tapped.
  Widget _insight(
    BuildContext context,
    RevealTimeline timeline,
    PlanInsight insight,
  ) => Semantics(
    key: _insightKey,
    container: true,
    liveRegion: true,
    child: TweenAnimationBuilder(
      key: ValueKey(_selected),
      tween: Tween(begin: 0.94, end: 1.0),
      duration:
          reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder:
          (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
      child: AccentCard(
        timeline: timeline,
        from: 0.76,
        card: context.lime,
        label: '${insight.emoji} ${insight.label}',
        title: insight.title,
        body: insight.body,
      ),
    ),
  );
}
