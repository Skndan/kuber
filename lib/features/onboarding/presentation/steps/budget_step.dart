import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/budget/presentation/period_items.dart';
import 'package:kuber/features/onboarding/presentation/widgets/pop_in.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/features/onboarding/presentation/widgets/step_intro.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/ui/keypad.dart';

/// Compares the budget with the money the user has now.
String budgetFitCopy(Money budget, Money available) {
  if (available.paise <= 0) {
    return 'Your card due takes all you have now, so this budget depends on '
        'money still to come.';
  }
  final have = 'You have ${available.toWholeAmount} now.';
  if (budget > available) {
    return '$have The other ${(budget - available).toWholeAmount} has to come '
        'in this month.';
  }
  if (budget == available) return '$have This budget uses all of it.';
  return '$have This budget leaves ${(available - budget).toWholeAmount} '
      'untouched.';
}

/// Compares the budget with the one the plan suggested.
({String emoji, String text}) budgetReaction(Money budget, Money suggested) {
  if (budget.paise <= 0) {
    return (emoji: '👆', text: 'Drag or type an amount');
  }
  if (budget < suggested) {
    return (
      emoji: '🌱',
      text: '${(suggested - budget).toWholeAmount} under your plan',
    );
  }
  if (budget > suggested) {
    return (
      emoji: '🔥',
      text: '${(budget - suggested).toWholeAmount} over your plan',
    );
  }
  return (emoji: '🎯', text: 'Right on your plan');
}

const _units = {
  'daily': (name: 'day', days: 1, step: 10),
  'weekly': (name: 'week', days: 7, step: 100),
  'monthly': (name: 'month', days: 30, step: 500),
  'yearly': (name: 'year', days: 365, step: 5000),
};

/// Drag or type the limit for the chosen period and see what it means for one day.
class BudgetStep extends StatefulWidget {
  const BudgetStep({
    super.key,
    required this.amount,
    required this.suggested,
    required this.onChanged,
    this.available,
    this.period = 'monthly',
    this.onPeriod,
  });

  final Money amount;

  /// What the plan worked out from the quiz.
  final Money suggested;

  /// From the accounts step. Null when no amount was entered.
  final Money? available;

  /// Gets zero when the field is cleared.
  final ValueChanged<Money> onChanged;

  /// 'daily', 'weekly', 'monthly' or 'yearly'.
  final String period;

  /// Called when the user picks a period. Hidden when null.
  final ValueChanged<String>? onPeriod;

  @override
  State<BudgetStep> createState() => _BudgetStepState();
}

class _BudgetStepState extends State<BudgetStep> {
  late final TextEditingController _controller;
  final _focus = FocusNode();

  Money get _typed => Money.tryParse(_controller.text) ?? Money.zero;

  ({String name, int days, int step}) get _unit => _units[widget.period]!;
  int get _sliderStep => _unit.step;

  /// Twice the plan, so the suggestion sits near the middle.
  double get _sliderMax =>
      math.max(_sliderStep * 40.0, widget.suggested.rupees * 2);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.amount.toInput);
    _focus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(covariant BudgetStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount != widget.amount && _typed != widget.amount) {
      _controller.text = widget.amount.toInput;
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_focusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _focusChanged() => setState(() {});

  void _slide(double value) {
    final amount = Money.rupees((value / _sliderStep).round() * _sliderStep);
    if (amount == widget.amount) return;
    HapticFeedback.selectionClick();
    _controller.text = amount.toInput;
    widget.onChanged(amount);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 16),
        StepIntro(
          title: 'Set your ${widget.period} budget',
          body:
              'This is the most you want to spend in a ${_unit.name}. '
              "We'll show what's left as you go.",
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final p in periodList)
              ChoiceChip(
                label: Text('${p.icon} ${p.name}'),
                showCheckmark: false,
                selected: p.value == widget.period,
                onSelected:
                    widget.onPeriod == null
                        ? null
                        : (_) => widget.onPeriod!(p.value),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _card(context),
        const SizedBox(height: 12),
        _reaction(context),
      ],
    );
  }

  Widget _card(BuildContext context) {
    final color = context.saffron.foreground;
    final max = _sliderMax;
    final shown = widget.amount.rupees.clamp(0.0, max).toDouble();

    return PosterCard(
      color: context.saffron.background,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'I want to spend up to',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            ExcludeSemantics(
              child: AnimatedScale(
                scale: 0.7 + 0.6 * shown / max,
                duration:
                    reduceMotion(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text(
                    '💰',
                    style: TextStyle(fontSize: 24),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _amount(context, color),
        const SizedBox(height: 4),
        Text(
          widget.amount > Money.zero && _unit.days > 1
              ? 'a ${_unit.name}, about '
                  '${(widget.amount ~/ _unit.days).toWholeAmount} a day'
              : 'a ${_unit.name}',
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: color.withValues(alpha: 0.24),
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.12),
          ),
          child: Slider(
            max: max,
            value: shown,
            semanticFormatterCallback:
                (value) =>
                    '${Money.rupees(value.round()).toWholeAmount} a ${_unit.name}',
            onChanged: _slide,
          ),
        ),
      ],
    );
  }

  /// The field shows plain digits, so a formatted copy covers it until tapped.
  Widget _amount(BuildContext context, Color color) {
    final typing = _focus.hasFocus;
    final style = posterStyle(context, color)?.copyWith(fontSize: 56);
    final fieldStyle = style?.copyWith(
      color: typing ? color : color.withValues(alpha: 0),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Semantics(
                  label: '${widget.period.toCapitalize()} budget',
                  child: KeypadField(
                    mode: KeypadMode.money,
                    controller: _controller,
                    focusNode: _focus,
                    style: fieldStyle,
                    formatters: [MoneyInputFormatter()],
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      prefixText: '₹',
                      prefixStyle: fieldStyle,
                      hintText: '0',
                      hintStyle: style?.copyWith(
                        color: color.withValues(alpha: typing ? 0.5 : 0),
                      ),
                    ),
                    onChanged: (_) => widget.onChanged(_typed),
                  ),
                ),
                if (!typing)
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.amount.toWholeAmount,
                          softWrap: false,
                          style: style,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (!typing)
            IconButton(
              onPressed: _focus.requestFocus,
              tooltip: 'Type an amount',
              color: color,
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
    );
  }

  /// Turns into a warning when the budget is more than the user has now.
  Widget _reaction(BuildContext context) {
    final available = widget.available;
    final hasAmount = widget.amount > Money.zero;
    final short = available != null && hasAmount && widget.amount > available;
    final reaction =
        short
            ? (emoji: '⚠️', text: 'More than you have now')
            : budgetReaction(widget.amount, widget.suggested);
    final fit =
        available == null || !hasAmount
            ? 'You can change this any time.'
            : budgetFitCopy(widget.amount, available);
    final background =
        short ? context.colors.errorContainer : context.lime.background;
    final foreground =
        short ? context.colors.onErrorContainer : context.lime.foreground;

    return PopIn(
      trigger: reaction.emoji,
      child: Semantics(
        container: true,
        liveRegion: short,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${reaction.emoji} ${reaction.text}',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                short ? '$fit You can still continue.' : fit,
                style: context.textTheme.bodyLarge?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
