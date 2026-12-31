import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

class ReminderStep extends StatelessWidget {
  const ReminderStep({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final ({int hour, int minute})? selected;
  final ValueChanged<({int hour, int minute})> onPick;

  static const _presets = [
    (label: '1 PM', hour: 13, minute: 0),
    (label: '7 PM', hour: 19, minute: 0),
    (label: '9 PM', hour: 21, minute: 0),
  ];

  bool get _custom {
    final time = selected;
    if (time == null) return false;
    return !_presets.any(
      (option) => option.hour == time.hour && option.minute == time.minute,
    );
  }

  String _customLabel(BuildContext context) {
    final time = selected!;
    return TimeOfDay(hour: time.hour, minute: time.minute).format(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'When should we remind you?',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        const Text('A missed day makes your budget look better than it is.'),
        const SizedBox(height: 16),
        for (final option in _presets)
          _TimeTile(
            label: option.label,
            selected:
                selected?.hour == option.hour &&
                selected?.minute == option.minute,
            onTap: () => onPick((hour: option.hour, minute: option.minute)),
          ),
        _TimeTile(
          label: _custom ? _customLabel(context) : 'Custom',
          selected: _custom,
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: selected?.hour ?? 20,
                minute: selected?.minute ?? 0,
              ),
            );
            if (time != null) {
              onPick((hour: time.hour, minute: time.minute));
            }
          },
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: context.textTheme.titleMedium?.copyWith(
                    color:
                        selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
