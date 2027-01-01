import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/domain/money_check.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/money_area_copy.dart';
import 'package:kuber/features/onboarding/presentation/widgets/month_diagram.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/reveal.dart';

/// Reveals the finding in order: headline, diagram, the fix, then the answers.
class MoneyCheckStep extends StatelessWidget {
  const MoneyCheckStep({super.key, required this.story});

  final MonthStory story;

  /// When the last headline line lands, as a fraction of the reveal.
  static const _landsAt = 0.4;

  /// The lead-in, then the key words split into the lines to show large.
  (String, List<String>) get _headline => switch (story.tight) {
    TightTime.lastWeek => ('Your money gets tight in', ['the last', 'week.']),
    TightTime.midMonth => ('Your money gets tight', ['mid-month.']),
    TightTime.early => ('Your money gets tight', ['soon after', 'payday.']),
    TightTime.never => ('Your month', ['holds up.']),
    null => ("Here's", ['your month.']),
  };

  String? get _secondLine {
    if (story.dips) {
      return switch (story.overspend) {
        Overspend.rightAway =>
          "You notice right away. That's a habit worth keeping.",
        Overspend.monthEnd => 'You find out at month end.',
        Overspend.runsOut => 'You find out when it runs out.',
        Overspend.never => "You don't find out when you've overspent.",
        null => null,
      };
    }
    if (story.tight != TightTime.never) return null;
    return story.hasWeakAreas
        ? 'One habit would help keep it that way.'
        : "You're already on top of it. Kuber keeps it all in one place.";
  }

  @override
  Widget build(BuildContext context) {
    final steady = story.tight == TightTime.never;

    return Reveal(
      hapticAt: _landsAt,
      builder:
          (context, timeline) => ListView(
            children: [
              _hero(context, timeline, steady ? context.lime : context.saffron),
              if (story.fixFirst case final area?) ...[
                const SizedBox(height: 12),
                AccentCard(
                  timeline: timeline,
                  from: 0.5,
                  card: steady ? context.saffron : context.lime,
                  label: 'Fix first',
                  title: moneyAreaLabel(area),
                  body: moneyAreaAction(area),
                ),
              ],
              if (story.facts.isNotEmpty) ...[
                const SizedBox(height: 24),
                timeline.fade(
                  0.7,
                  0.78,
                  Text(
                    'You told us',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 12,
                  children: [
                    for (final (i, fact) in story.facts.indexed)
                      _sticker(context, timeline, i, fact),
                  ],
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
    );
  }

  Widget _hero(BuildContext context, RevealTimeline timeline, CardColors card) {
    final (lead, lines) = _headline;
    final second = _secondLine;

    return PosterCard(
      color: card.background,
      children: [
        PosterHeadline(
          timeline: timeline,
          landsAt: _landsAt,
          lead: lead,
          lines: lines,
          color: card.foreground,
        ),
        if (second != null) ...[
          const SizedBox(height: 12),
          timeline.fade(
            _landsAt,
            0.5,
            Text(
              second,
              style: context.textTheme.titleLarge?.copyWith(
                color: card.foreground,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        timeline.fade(
          _landsAt,
          0.55,
          MonthDiagram(
            story: story,
            card: card,
            entrance: timeline.between(_landsAt, 0.55),
          ),
        ),
      ],
    );
  }

  /// One answer, pressed onto the page at a slight angle.
  Widget _sticker(
    BuildContext context,
    RevealTimeline timeline,
    int index,
    MonthFact fact,
  ) {
    final (emoji, label) = _fact(fact);
    final start = 0.74 + index * 0.06;
    const turns = [-0.006, 0.005, -0.004];

    return timeline.fade(
      start,
      start + 0.06,
      ScaleTransition(
        alignment: Alignment.centerLeft,
        scale: timeline
            .between(start, start + 0.14, Curves.easeOutBack)
            .drive(Tween(begin: 1.35, end: 1)),
        child: RotationTransition(
          turns: AlwaysStoppedAnimation(turns[index % turns.length]),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(label, style: context.textTheme.titleMedium),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Uses the emoji from the quiz option, so the answer is easy to recognise.
  (String, String) _fact(MonthFact fact) {
    if (fact.smallPerDay case final count?) {
      return (
        '🪙',
        switch (count) {
          1 => '1-2 small payments a day',
          3 => '3-5 small payments a day',
          _ => '6 or more small payments a day',
        },
      );
    }
    if (fact.strength case final strength?) {
      return switch (strength) {
        MonthStrength.knowsLastMonth => ('🎯', 'You know last month exactly'),
        MonthStrength.writtenBudget => ('📝', 'You have a written budget'),
        MonthStrength.noticesRightAway => (
          '⚡',
          'You notice overspending right away',
        ),
      };
    }
    return switch (fact.area) {
      MoneyArea.knowing => switch (fact.lastMonth) {
        LastMonth.rough => ('🤏', 'Only a rough idea of last month'),
        _ => ('❓', 'No idea what last month cost'),
      },
      MoneyArea.planning => switch (fact.budgeting) {
        Budgeting.rough => ('🧠', 'A rough budget in your head'),
        _ => ('🚫', 'No monthly budget'),
      },
      MoneyArea.early => switch (fact.overspend) {
        Overspend.monthEnd => ('📅', 'You find out at month end'),
        Overspend.runsOut => ('🫙', 'You find out when money runs out'),
        _ => ('❓', "You don't find out when you've overspent"),
      },
      MoneyArea.oneView => switch (fact.places) {
        Places.many => ('👛', 'Four or more places to spend from'),
        Places.three => ('👛', 'Three places to spend from'),
        Places.two => ('👛', 'Two places to spend from'),
        _ => ('👛', 'Two or three places to spend from'),
      },
      MoneyArea.consistency => switch (fact.triedBefore) {
        TriedBefore.quitInWeek => ('⏱️', 'Stopped tracking within a week'),
        TriedBefore.quitInMonths => (
          '📅',
          'Stopped tracking after a few months',
        ),
        _ => ('🌱', 'Never tried tracking'),
      },
      null => ('', ''),
    };
  }
}
