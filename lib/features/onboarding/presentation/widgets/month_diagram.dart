import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/domain/month_story.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

/// Money left over the month, sketched from the answers without any amounts.
///
/// The line starts steady, then falls into the dip once [entrance] begins.
class MonthDiagram extends StatefulWidget {
  const MonthDiagram({
    super.key,
    required this.story,
    required this.card,
    required this.entrance,
  });

  final MonthStory story;

  /// Colors of the card behind the diagram.
  final CardColors card;

  final Animation<double> entrance;

  @override
  State<MonthDiagram> createState() => _MonthDiagramState();
}

class _MonthDiagramState extends State<MonthDiagram> {
  static const _steps = 40;
  static const _steady = 0.75;
  static const _low = 0.14;

  late var _entered = widget.entrance.value > 0;

  @override
  void initState() {
    super.initState();
    widget.entrance.addListener(_onEntrance);
  }

  @override
  void didUpdateWidget(MonthDiagram oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.entrance.removeListener(_onEntrance);
    widget.entrance.addListener(_onEntrance);
  }

  @override
  void dispose() {
    widget.entrance.removeListener(_onEntrance);
    super.dispose();
  }

  void _onEntrance() {
    if (_entered || widget.entrance.value == 0) return;
    setState(() => _entered = true);
  }

  /// Height of the line at [at], a fraction of the month.
  double _left(double at) {
    // A gentle wave, so the flat stretches still look alive.
    final wave = 0.05 * math.sin(at * 4 * math.pi);
    final from = widget.story.dipStartsAt;
    final to = widget.story.lowAt;
    if (!_entered || from == null || to == null) return _steady + wave;
    final fallen = Curves.easeInOut.transform(
      ((at - from) / (to - from)).clamp(0.0, 1.0),
    );
    return _steady - (_steady - _low) * fallen + wave * (1 - 0.5 * fallen);
  }

  static int _step(double at) => (at * _steps).round();

  ChartMarker _marker(double at, Color color) => ChartMarker(
    category: '${_step(at)}',
    value: _left(_step(at) / _steps),
    color: color,
    borderColor: widget.card.foreground,
  );

  @override
  Widget build(BuildContext context) {
    final ink = widget.card.foreground;
    final kuber = widget.card.background;
    final findOutAt = widget.story.findOutAt;
    final couldSeeAt = widget.story.couldSeeAt;
    final caption = context.textTheme.bodyMedium?.copyWith(color: ink);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The headline above already says what the line shows. Touches go to
        // the page, where a tap finishes the opening.
        ExcludeSemantics(
          child: IgnorePointer(
            child: SizedBox(
              height: 150,
              child: ShadcnChartView(
                loadingBuilder: (_) => const SizedBox.shrink(),
                data: CategoryAreaChartData(
                  bare: true,
                  animate: _entered && !reduceMotion(context),
                  showGrid: false,
                  showXAxis: false,
                  gradient: true,
                  curve: ChartCurve.monotone,
                  strokeWidth: 4,
                  maxValue: 1,
                  series: [ChartSeries(key: 'left', label: 'Left', color: ink)],
                  data: [
                    for (var i = 0; i <= _steps; i++)
                      CategorySeriesPoint(
                        category: '$i',
                        values: {'left': _left(i / _steps)},
                      ),
                  ],
                  markers: [
                    if (_entered && couldSeeAt != null)
                      _marker(couldSeeAt, kuber),
                    if (_entered && findOutAt != null) _marker(findOutAt, ink),
                  ],
                ),
              ),
            ),
          ),
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              Expanded(child: Text('Month start', style: caption)),
              Expanded(
                child: Text(
                  'Month end',
                  textAlign: TextAlign.end,
                  style: caption,
                ),
              ),
            ],
          ),
        ),
        if (couldSeeAt != null) ...[
          const SizedBox(height: 12),
          _key(kuber, 'With Kuber, you could see it here'),
        ],
        if (findOutAt != null) ...[
          const SizedBox(height: 8),
          _key(
            ink,
            widget.story.overspend == Overspend.rightAway
                ? 'You notice here'
                : 'You find out here',
          ),
        ],
      ],
    );
  }

  /// What a dot on the line means.
  Widget _key(Color fill, String label) => Row(
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: widget.card.foreground, width: 3),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: context.textTheme.titleMedium?.copyWith(
            color: widget.card.foreground,
          ),
        ),
      ),
    ],
  );
}
