import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/components/motion/reveal.dart';

typedef CardColors = ({Color background, Color foreground});

extension PosterColors on BuildContext {
  CardColors get saffron => (
    background: colors.primaryContainer,
    foreground: colors.onPrimaryContainer,
  );
  CardColors get lime => (
    background: colors.tertiaryContainer,
    foreground: colors.onTertiaryContainer,
  );
}

TextStyle? posterStyle(BuildContext context, Color color) =>
    context.textTheme.displayMedium?.copyWith(
      fontSize: 72,
      fontWeight: FontWeight.w800,
      letterSpacing: -2.5,
      height: 1,
      color: color,
    );

/// The large card at the top of a result page.
class PosterCard extends StatelessWidget {
  const PosterCard({super.key, required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// A small lead-in, then [lines] sliding up large. The last lands at [landsAt].
class PosterHeadline extends StatelessWidget {
  const PosterHeadline({
    super.key,
    required this.timeline,
    required this.landsAt,
    required this.lead,
    required this.lines,
    required this.color,
  });

  final RevealTimeline timeline;
  final double landsAt;
  final String lead;
  final List<String> lines;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final step = (landsAt - 0.1) / (lines.length + 1);
    return Semantics(
      header: true,
      container: true,
      label: '$lead ${lines.join(' ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosterLead(timeline: timeline, text: lead, color: color),
          // Scales the lines together, so they stay the same size.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, line) in lines.indexed)
                  ClipRect(
                    child: SlideTransition(
                      position: timeline
                          .between(0.1 + step * i, 0.1 + step * (i + 2))
                          .drive(
                            Tween(begin: const Offset(0, 1), end: Offset.zero),
                          ),
                      child: Text(
                        line,
                        softWrap: false,
                        style: posterStyle(context, color),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PosterLead extends StatelessWidget {
  const PosterLead({
    super.key,
    required this.timeline,
    required this.text,
    required this.color,
  });

  final RevealTimeline timeline;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => timeline.fade(
    0,
    0.12,
    Text(
      text,
      style: context.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

/// The contrasting card that springs in under a poster, starting at [from].
class AccentCard extends StatelessWidget {
  const AccentCard({
    super.key,
    required this.timeline,
    required this.from,
    required this.card,
    required this.label,
    required this.title,
    required this.body,
  });

  final RevealTimeline timeline;
  final double from;
  final CardColors card;
  final String label;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final color = card.foreground;
    return timeline.fade(
      from,
      from + 0.08,
      SlideTransition(
        position: timeline
            .between(from, from + 0.24, Curves.easeOutBack)
            .drive(Tween(begin: const Offset(0, 0.35), end: Offset.zero)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: context.textTheme.titleMedium?.copyWith(color: color),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.1,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: context.textTheme.bodyLarge?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
