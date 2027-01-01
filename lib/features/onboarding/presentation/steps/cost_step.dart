import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/money_plan.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';
import 'package:kuber/features/onboarding/presentation/widgets/big_number.dart';
import 'package:kuber/features/onboarding/presentation/widgets/goal_bar.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/features/onboarding/presentation/widgets/wave_panel.dart';
import 'package:kuber/product/components/motion/reveal.dart';

/// One yearly number the user changes by dragging a wave.
class CostStep extends StatefulWidget {
  const CostStep({
    super.key,
    required this.quiz,
    required this.plan,
    required this.onCut,
    required this.onKeep,
    required this.onChangeEnd,
  });

  final QuizAnswers quiz;
  final MoneyPlan plan;
  final ValueChanged<int> onCut;
  final ValueChanged<Money> onKeep;
  final VoidCallback onChangeEnd;

  static const dragArrowKey = Key('drag-arrow');

  static const keepStops = [
    Money.rupees(500),
    Money.rupees(1000),
    Money.rupees(2000),
    Money.rupees(3000),
    Money.rupees(5000),
    Money.rupees(7500),
    Money.rupees(10000),
  ];

  @override
  State<CostStep> createState() => _CostStepState();
}

class _CostStepState extends State<CostStep> {
  static const _landsAt = 0.45;
  var _hint = true;
  var _wasCovered = false;

  bool get _small => widget.quiz.smallPerYear != null;

  String get _goal => switch (widget.quiz.savingFor) {
    SavingFor.emergency => 'your emergency fund',
    SavingFor.trip => 'your trip',
    SavingFor.debt => 'clearing a debt',
    SavingFor.purchase => 'something you want',
    SavingFor.family => 'your family',
    null => 'what you are saving for',
  };

  String get _goalEmoji => switch (widget.quiz.savingFor) {
    SavingFor.emergency => '🛟',
    SavingFor.trip => '✈️',
    SavingFor.debt => '💳',
    SavingFor.purchase => '🛍️',
    SavingFor.family => '👨‍👩‍👧',
    null => '🎯',
  };

  void _hideHint() {
    if (_hint) setState(() => _hint = false);
  }

  int get _keepStop {
    final amount =
        widget.quiz.keepPerMonth ??
        widget.quiz.savingTarget ??
        CostStep.keepStops[2];
    final index = CostStep.keepStops.indexWhere(
      (stop) => stop.paise == amount.paise,
    );
    return index < 0 ? 2 : index;
  }

  Money get _keep => CostStep.keepStops[_keepStop];

  Money _shownYearly(double rise) {
    final yearly = widget.quiz.smallPerYear!;
    final cut = (widget.quiz.cutTenths * rise).round();
    return yearly - (yearly * cut ~/ 10);
  }

  String _count(Money amount, double progress) =>
      (progress >= 1
              ? amount
              : Money.rupees((amount.rupees * progress).round()))
          .toWholeAmount;

  void _coverHaptic(Money? freed, Money? target) {
    if (freed == null || target == null) return;
    final covered = freed.paise >= target.paise;
    if (covered && !_wasCovered) HapticFeedback.mediumImpact();
    _wasCovered = covered;
  }

  @override
  Widget build(BuildContext context) {
    return Reveal(
      hapticAt: _landsAt,
      builder: (context, timeline) {
        return AnimatedBuilder(
          animation: timeline.between(0, 1),
          builder: (context, _) {
            final rise = timeline.isDone ? 1.0 : timeline.between(0.5, 1).value;
            return _page(context, timeline, rise);
          },
        );
      },
    );
  }

  Widget _page(BuildContext context, RevealTimeline timeline, double rise) {
    final count = timeline.between(0.08, _landsAt).value;
    final counting = count < 1 && !timeline.isDone;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final scroll = constraints.maxHeight < 500 || scale > 1.3;
        final cut =
            counting
                ? 0
                : (widget.quiz.cutTenths * (timeline.isDone ? 1 : rise))
                    .round();
        final freed =
            widget.quiz.smallDaily == null
                ? Money.zero
                : (widget.quiz.smallDaily! * 30 * cut) ~/ 10;
        final panel = SizedBox(
          height: scroll ? 420 * scale.clamp(1, 2) : null,
          child:
              _small
                  ? _smallPanel(context, timeline, rise, count, counting)
                  : _keepPanel(context, timeline, count, counting),
        );
        final goal =
            _small && widget.plan.savingTarget != null
                ? GoalBar(
                  goal: _goal,
                  emoji: _goalEmoji,
                  freed: freed,
                  target: widget.plan.savingTarget!,
                )
                : null;

        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (scroll) panel else Expanded(child: panel),
            if (goal != null) ...[const SizedBox(height: 12), goal],
          ],
        );
        return scroll ? SingleChildScrollView(child: column) : column;
      },
    );
  }

  Widget _smallPanel(
    BuildContext context,
    RevealTimeline timeline,
    double rise,
    double count,
    bool counting,
  ) {
    final yearly = widget.quiz.smallPerYear!;
    final shown = counting ? yearly : _shownYearly(timeline.isDone ? 1 : rise);
    final cut =
        counting
            ? 0
            : (widget.quiz.cutTenths * (timeline.isDone ? 1 : rise)).round();
    final freed =
        widget.quiz.smallDaily == null
            ? null
            : (widget.quiz.smallDaily! * 30 * cut) ~/ 10;
    _coverHaptic(freed, widget.plan.savingTarget);

    return WavePanel(
      stops: 6,
      stop: counting || rise < 1 ? (2 * rise).round() : widget.quiz.cutTenths,
      level:
          timeline.isDone
              ? null
              : timeline
                  .between(0.5, 1)
                  .drive(Tween(begin: 0.30, end: 0.30 + (0.62 - 0.30) * 2 / 5)),
      onHandleDown: () {
        timeline.finish();
        _hideHint();
      },
      onChanged: (stop) {
        _hideHint();
        widget.onCut(stop);
      },
      onChangeEnd: widget.onChangeEnd,
      hint: _hint ? _dragHint(context) : null,
      semanticsValue:
          cut == 0
              ? 'Nothing kept'
              : '${((widget.quiz.smallDaily! * 30 * cut) ~/ 10).toWholeAmount} a month back',
      top: _top(
        context,
        lead:
            cut == 0
                ? '🪙 If nothing changes'
                : '🪙 If you spend ${cut * 10}% less',
        number: counting ? _count(yearly, count) : shown.toWholeAmount,
        widest: yearly.toWholeAmount,
        line: 'a year on small payments.',
      ),
      bottom: _bottom(
        context,
        title:
            freed == null || cut == 0
                ? 'Nothing kept yet'
                : '💚 ${freed.toWholeAmount} a month back',
      ),
    );
  }

  Widget _keepPanel(
    BuildContext context,
    RevealTimeline timeline,
    double count,
    bool counting,
  ) {
    final yearly = _keep * 12;
    return WavePanel(
      stops: CostStep.keepStops.length,
      stop: _keepStop,
      onHandleDown: () {
        timeline.finish();
        _hideHint();
      },
      onChanged: (stop) {
        _hideHint();
        widget.onKeep(CostStep.keepStops[stop]);
      },
      onChangeEnd: widget.onChangeEnd,
      hint: _hint ? _dragHint(context) : null,
      semanticsValue: '${_keep.toWholeAmount} a month',
      top: _top(
        context,
        lead: '$_goalEmoji In a year, you could have',
        number: counting ? _count(yearly, count) : yearly.toWholeAmount,
        widest: (CostStep.keepStops.last * 12).toWholeAmount,
        line: 'for $_goal.',
      ),
      bottom: _bottom(
        context,
        title: '$_goalEmoji Keep ${_keep.toWholeAmount} a month',
      ),
    );
  }

  Widget _top(
    BuildContext context, {
    required String lead,
    required String number,
    required String widest,
    required String line,
  }) {
    final color = context.colors.onInverseSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          lead,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        BigNumber(
          text: number,
          widest: widest,
          style: posterStyle(context, context.colors.inversePrimary),
        ),
        const SizedBox(height: 4),
        Text(
          line,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _dragHint(BuildContext context) {
    final color = context.lime.foreground;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/svg/arrow.svg',
            key: CostStep.dragArrowKey,
            height: 48,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          Text(
            'Drag the wave',
            style: context.textTheme.bodyLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _bottom(BuildContext context, {required String title}) {
    final color = context.lime.foreground;
    return Text(
      title,
      style: context.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      ),
    );
  }
}
