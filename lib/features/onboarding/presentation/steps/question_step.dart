import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class QuestionStep extends StatefulWidget {
  const QuestionStep({
    super.key,
    required this.question,
    required this.options,
    required this.selected,
    required this.multi,
    required this.onSelect,
  });

  final String question;
  final List<(String label, String emoji)> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onSelect;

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
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (widget.multi)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Pick at least one.', textAlign: TextAlign.center),
          ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: widget.options.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final option = widget.options[index];
              final isSelected = widget.selected.contains(option.$1);
              final tile = PressableScale(
                key: ValueKey(option.$1),
                onTap: () => widget.onSelect(option.$1),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: AnimatedContainer(
                    duration:
                        reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outlineVariant,
                        width: 2,
                      ),
                      color:
                          isSelected
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : Theme.of(context).colorScheme.surface,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Text(option.$2, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(option.$1)),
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
            },
          ),
        ),
      ],
    );
  }
}
