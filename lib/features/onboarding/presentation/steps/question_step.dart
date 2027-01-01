import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

enum QuestionLayout { rows, grid, numbers, stacked }

QuestionLayout layoutFor(OnboardingStep step) => switch (step) {
  OnboardingStep.categories || OnboardingStep.focus => QuestionLayout.stacked,
  OnboardingStep.savingTarget ||
  OnboardingStep.smallAmount ||
  OnboardingStep.income ||
  OnboardingStep.monthStart ||
  OnboardingStep.dailyTime ||
  OnboardingStep.smallCount ||
  OnboardingStep.places => QuestionLayout.numbers,
  _ => QuestionLayout.rows,
};

class QuestionStep extends StatefulWidget {
  const QuestionStep({
    super.key,
    required this.question,
    required this.options,
    required this.selected,
    required this.multi,
    required this.onSelect,
    this.layout = QuestionLayout.rows,
    this.chapterMessage,
  });

  final String question;
  final List<(String label, String emoji)> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onSelect;
  final QuestionLayout layout;
  final String? chapterMessage;

  @override
  State<QuestionStep> createState() => _QuestionStepState();
}

class _QuestionStepState extends State<QuestionStep> {
  var _entered = false;
  Timer? _entrance;

  @override
  void initState() {
    super.initState();
    _scheduleEntrance();
  }

  void _scheduleEntrance() {
    _entrance?.cancel();
    final lastDelay = 40 * (widget.options.length - 1).clamp(0, 20);
    _entrance = Timer(Duration(milliseconds: 220 + lastDelay), () {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void didUpdateWidget(covariant QuestionStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question != widget.question) {
      _entered = false;
      _scheduleEntrance();
    }
  }

  @override
  void dispose() {
    _entrance?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotion(context);
    final playEntrance = !reduce && !_entered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.question,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            height: 1.15,
          ),
        ),
        if (widget.chapterMessage != null) ...[
          Text(
            widget.chapterMessage!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (widget.multi)
          Text(
            'Pick at least one.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        const SizedBox(height: 8),
        Expanded(child: _options(playEntrance, reduce)),
      ],
    );
  }

  Widget _options(bool playEntrance, bool reduce) {
    if (widget.layout == QuestionLayout.grid ||
        widget.layout == QuestionLayout.stacked) {
      final stacked = widget.layout == QuestionLayout.stacked;
      final textScale = MediaQuery.textScalerOf(context).scale(1);
      return GridView.builder(
        itemCount: widget.options.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          // Stacked tiles need room for emoji, gap, and a wrapping label.
          childAspectRatio: stacked ? 1.55 / textScale : 1.55,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (context, index) => _tile(index, playEntrance, reduce),
      );
    }
    if (widget.layout == QuestionLayout.numbers) {
      return GridView.builder(
        itemCount: widget.options.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.7,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (context, index) => _tile(index, playEntrance, reduce),
      );
    }
    return ListView.separated(
      itemCount: widget.options.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _tile(index, playEntrance, reduce),
    );
  }

  Widget _tile(int index, bool playEntrance, bool reduce) {
    final option = widget.options[index];
    final isSelected = widget.selected.contains(option.$1);
    final colors = Theme.of(context).colorScheme;
    final numbers = widget.layout == QuestionLayout.numbers;
    final stacked = widget.layout == QuestionLayout.stacked;
    final tile = PressableScale(
      key: ValueKey(option.$1),
      onTap: () => widget.onSelect(option.$1),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color:
                isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child:
              numbers
                  ? Center(
                    child: Text(
                      option.$1,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color:
                            isSelected
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                      ),
                    ),
                  )
                  : stacked
                  ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          option.$2,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        option.$1,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(
                          color:
                              isSelected
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                        ),
                      ),
                    ],
                  )
                  : Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          option.$2,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option.$1,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color:
                                    isSelected
                                        ? colors.onPrimaryContainer
                                        : colors.onSurface,
                              ),
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
    if (!playEntrance) return tile;
    return tile
        .animate(key: ValueKey('enter-${option.$1}'))
        .fadeIn(delay: (40 * index).ms, duration: 200.ms)
        .slideY(begin: 0.08, delay: (40 * index).ms);
  }
}
