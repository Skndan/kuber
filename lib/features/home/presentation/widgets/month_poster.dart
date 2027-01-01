import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/presentation/widgets/bubble_pile.dart';
import 'package:kuber/features/onboarding/presentation/widgets/big_number.dart';
import 'package:kuber/features/onboarding/presentation/widgets/pop_in.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/motion/reveal.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

typedef SpendBubble =
    ({
      String id,
      String emoji,
      String name,
      Color color,
      Money amount,
      bool watched,
    });

const _maxBubbles = 6;
const _plainColor = Color(0xFF9E9E9E);

/// One bubble per row of [rows], which are largest first. Past six, the
/// smallest share one. A category in [watched] always keeps its own.
List<SpendBubble> spendBubbles(
  List<({Category category, Money amount})> rows, {
  Set<String> watched = const {},
}) {
  var kept = rows;
  if (rows.length > _maxBubbles) {
    kept = rows.take(_maxBubbles - 1).toList();
    bool isWatched(({Category category, Money amount}) row) =>
        watched.contains(row.category.name);
    final missed = rows.skip(_maxBubbles - 1).where(isWatched).firstOrNull;
    if (missed != null && !kept.any(isWatched)) kept.last = missed;
  }
  final rest = rows
      .where((row) => !kept.contains(row))
      .fold(Money.zero, (sum, row) => sum + row.amount);

  return [
    for (final (:category, :amount) in kept)
      (
        id: category.id,
        emoji: category.icon.isEmpty ? '🪙' : category.icon,
        name: category.name,
        color:
            category.color == 0
                ? _plainColor
                : Color(category.color | 0xFF000000),
        amount: amount,
        watched: watched.contains(category.name),
      ),
    if (rest > Money.zero)
      (
        id: 'rest',
        emoji: '🧺',
        name: 'Everything else',
        color: _plainColor,
        amount: rest,
        watched: false,
      ),
  ];
}

/// The month's spending: the total counts up and each category drops in as a
/// bubble. A tap explains one.
class MonthPoster extends StatefulWidget {
  const MonthPoster({
    super.key,
    required this.rows,
    required this.onLog,
    this.watchedArea,
    this.watched = const {},
    this.againstLastMonth,
  });

  final List<({Category category, Money amount})> rows;
  final VoidCallback onLog;

  /// How much more than by this day last month. Null when unknown.
  final Money? againstLastMonth;

  /// What the user chose to spend less on, and the categories it covers.
  final String? watchedArea;
  final Set<String> watched;

  @override
  State<MonthPoster> createState() => _MonthPosterState();
}

class _MonthPosterState extends State<MonthPoster> {
  static const _countedAt = 0.4;
  static const _fallTime = 0.3;
  static const _fallGap = 0.06;
  static const _badge = 24.0;

  String? _selected;

  double _fallsAt(int index) => 0.25 + index * _fallGap;

  /// [Curves.bounceOut] first touches the ground at 1 / 2.75 of its run.
  double _landsAt(int index) => _fallsAt(index) + _fallTime / 2.75;

  @override
  Widget build(BuildContext context) {
    if (widget.rows.isEmpty) return _empty(context);

    final bubbles = spendBubbles(widget.rows, watched: widget.watched);
    final total = bubbles.fold(Money.zero, (sum, b) => sum + b.amount);
    final selected =
        bubbles.where((b) => b.id == _selected).firstOrNull ?? bubbles.first;

    return Reveal(
      key: const ValueKey('spent'),
      duration: const Duration(milliseconds: 2000),
      hapticAt: _landsAt(bubbles.length - 1),
      builder:
          (context, timeline) => PosterCard(
            color: context.colors.inverseSurface,
            children: [
              _total(context, timeline, total),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder:
                    (context, constraints) => _pile(
                      context,
                      timeline,
                      bubbles,
                      selected.id,
                      constraints.maxWidth,
                    ),
              ),
              if (_selected == null && bubbles.length > 1)
                timeline.fade(
                  0.9,
                  1,
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      '👆 Tap a bubble',
                      style: context.textTheme.bodyLarge?.copyWith(
                        color: context.colors.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              timeline.fade(0.8, 0.95, _insight(context, selected, total)),
            ],
          ),
    );
  }

  Widget _total(BuildContext context, RevealTimeline timeline, Money total) {
    final color = context.colors.onInverseSurface;
    final count = timeline.between(0.06, _countedAt);
    final text = total.toWholeAmount;
    // Without this, a small total would stretch across the card.
    const roomFor = '₹88,888';
    final untouched =
        widget.watchedArea != null &&
        widget.watched.isNotEmpty &&
        !widget.rows.any((row) => widget.watched.contains(row.category.name));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosterLead(timeline: timeline, text: 'This month', color: color),
        const SizedBox(height: 4),
        AnimatedBuilder(
          animation: count,
          builder:
              (context, _) => BigNumber(
                text:
                    Money.rupees(
                      (total.rupees * count.value).round(),
                    ).toWholeAmount,
                widest: text.length > roomFor.length ? text : roomFor,
                semanticsLabel: text,
                style: posterStyle(context, context.colors.inversePrimary),
              ),
        ),
        Text(
          'spent so far',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        if (widget.againstLastMonth case final more?)
          timeline.fade(
            _countedAt,
            _countedAt + 0.1,
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _against(more),
                style: context.textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ),
        if (untouched)
          timeline.fade(
            _countedAt,
            _countedAt + 0.1,
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '🎉 Nothing on ${widget.watchedArea} yet',
                style: context.textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ),
      ],
    );
  }

  String _against(Money more) {
    if (more.paise.abs() < 100) return '⚖️ Same as this time last month';
    return more < Money.zero
        ? '📉 ${(-more).toWholeAmount} less than this time last month'
        : '📈 ${more.toWholeAmount} more than this time last month';
  }

  Widget _pile(
    BuildContext context,
    RevealTimeline timeline,
    List<SpendBubble> bubbles,
    String selected,
    double width,
  ) {
    final pile = pileBubbles([for (final b in bubbles) b.amount.rupees], width);
    return SizedBox(
      height: pile.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, bubble) in bubbles.indexed)
            AnimatedPositioned(
              key: ValueKey(bubble.id),
              duration:
                  reduceMotion(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              left: pile.spots[i].center.dx - pile.spots[i].radius,
              top: pile.spots[i].center.dy - pile.spots[i].radius,
              width: pile.spots[i].radius * 2,
              height: pile.spots[i].radius * 2,
              child: _falling(
                timeline,
                i,
                _bubble(
                  context,
                  timeline,
                  bubble,
                  radius: pile.spots[i].radius,
                  selected: bubble.id == selected,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Drops in from above, rolls upright and bounces.
  Widget _falling(RevealTimeline timeline, int index, Widget child) {
    final start = _fallsAt(index);
    final fall = timeline.between(start, start + _fallTime, Curves.bounceOut);
    final spin = index.isEven ? -0.6 : 0.6;
    return timeline.fade(
      start,
      start + 0.04,
      AnimatedBuilder(
        animation: fall,
        builder: (context, child) {
          final left = 1 - fall.value;
          return Transform.translate(
            offset: Offset(0, -240 * left),
            child: Transform.rotate(angle: spin * left, child: child),
          );
        },
        child: child,
      ),
    );
  }

  Widget _bubble(
    BuildContext context,
    RevealTimeline timeline,
    SpendBubble bubble, {
    required double radius,
    required bool selected,
  }) {
    final duration =
        reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 260);
    final onColor =
        ThemeData.estimateBrightnessForColor(bubble.color) == Brightness.dark
            ? Colors.white
            : Colors.black;
    // Just inside the top right edge, so the next bubble cannot cover it.
    final badgeInset = radius - (radius - _badge / 2) / sqrt2 - _badge / 2;
    void select() {
      timeline.finish();
      setState(() => _selected = bubble.id);
    }

    return Semantics(
      button: true,
      selected: selected,
      label: '${bubble.name}, ${bubble.amount.toWholeAmount}',
      excludeSemantics: true,
      onTap: select,
      child: AnimatedScale(
        scale: selected ? 1.06 : 1,
        duration: duration,
        curve: Curves.easeOutBack,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // Keeps taps inside the circle, since the corners overlap.
            ClipOval(
              child: PressableScale(
                onTap: select,
                child: AnimatedContainer(
                  duration: duration,
                  padding: EdgeInsets.all(radius * 0.26),
                  decoration: BoxDecoration(
                    color: bubble.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          selected
                              ? context.lime.background
                              : context.lime.background.withValues(alpha: 0),
                      width: 4,
                    ),
                  ),
                  child: FittedBox(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          bubble.emoji,
                          style: const TextStyle(fontSize: 26),
                        ),
                        if (radius >= 40)
                          Text(
                            bubble.amount.toWholeAmount,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: onColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (bubble.watched)
              Positioned(
                top: badgeInset,
                right: badgeInset,
                width: _badge,
                height: _badge,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.lime.background,
                      shape: BoxShape.circle,
                    ),
                    child: const FittedBox(child: Text('👀')),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _insight(BuildContext context, SpendBubble bubble, Money total) {
    final color = context.lime.foreground;
    final percent = (bubble.amount.ratioOf(total) * 100).round();
    final share =
        percent < 1
            ? 'Less than 1% of this month.'
            : '$percent% of this month.';

    return Semantics(
      container: true,
      liveRegion: true,
      child: PopIn(
        trigger: bubble.id,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.lime.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${bubble.emoji} ${bubble.name}',
                style: context.textTheme.titleMedium?.copyWith(color: color),
              ),
              const SizedBox(height: 4),
              Text(
                bubble.amount.toWholeAmount,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.1,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                bubble.watched
                    ? '$share You picked this one to cut down.'
                    : share,
                style: context.textTheme.bodyLarge?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) => Reveal(
    key: const ValueKey('empty'),
    duration: const Duration(milliseconds: 1200),
    builder:
        (context, timeline) => PosterCard(
          color: context.colors.inverseSurface,
          children: [
            PosterHeadline(
              timeline: timeline,
              landsAt: 0.7,
              lead: 'This month',
              lines: const ['Nothing', 'spent yet.'],
              color: context.colors.onInverseSurface,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.onLog,
              style: FilledButton.styleFrom(
                backgroundColor: context.lime.background,
                foregroundColor: context.lime.foreground,
              ),
              child: const Text('Log an expense'),
            ),
          ],
        ),
  );
}
