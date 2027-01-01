import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/presentation/widgets/pop_in.dart';
import 'package:kuber/features/onboarding/presentation/widgets/step_intro.dart';
import 'package:kuber/features/profile/domain/reminder_content.dart';

/// Pick a time, see the reminder that will arrive, and agree to get it.
class ReminderStep extends StatelessWidget {
  const ReminderStep({
    super.key,
    required this.selected,
    required this.example,
    required this.onPick,
  });

  final ({int hour, int minute})? selected;

  /// One of the messages the daily reminder can send.
  final NotificationContent example;
  final ValueChanged<({int hour, int minute})> onPick;

  static const _presets = [
    (emoji: '☀️', label: 'After lunch', time: '1 PM', hour: 13, minute: 0),
    (emoji: '🌆', label: 'Evening', time: '7 PM', hour: 19, minute: 0),
    (emoji: '🌙', label: 'Before bed', time: '9 PM', hour: 21, minute: 0),
  ];

  bool get _custom {
    final time = selected;
    if (time == null) return false;
    return !_presets.any(
      (option) => option.hour == time.hour && option.minute == time.minute,
    );
  }

  String? _selectedTime(BuildContext context) {
    final time = selected;
    if (time == null) return null;
    return TimeOfDay(hour: time.hour, minute: time.minute).format(context);
  }

  @override
  Widget build(BuildContext context) {
    final time = _selectedTime(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 16),
              const StepIntro(
                title: 'Pick a time for your daily reminder',
                body:
                    'One nudge a day to add what you spent. '
                    'A missed day makes your budget look better than it is.',
              ),
              const SizedBox(height: 16),
              PopIn(
                trigger: time,
                child: _Preview(time: time, example: example),
              ),
              const SizedBox(height: 16),
              for (final option in _presets)
                _TimeTile(
                  emoji: option.emoji,
                  label: option.label,
                  time: option.time,
                  selected:
                      selected?.hour == option.hour &&
                      selected?.minute == option.minute,
                  onTap:
                      () => onPick((hour: option.hour, minute: option.minute)),
                ),
              _TimeTile(
                emoji: '⏰',
                label: 'My own time',
                time: _custom ? time : null,
                selected: _custom,
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: selected?.hour ?? 20,
                      minute: selected?.minute ?? 0,
                    ),
                  );
                  if (picked != null) {
                    onPick((hour: picked.hour, minute: picked.minute));
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const _NotificationConsent(),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Says what the system prompt is for before the button opens it. Sits outside
/// the list so it is always in view.
class _NotificationConsent extends StatelessWidget {
  const _NotificationConsent();

  @override
  Widget build(BuildContext context) => Text(
    'When you tap Remind me, your phone may ask to allow notifications. '
    'Kuber uses them only for your daily reminder. '
    'You can turn it off any time in Profile.',
    textAlign: TextAlign.center,
    style: context.textTheme.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// Drawn like a phone notification.
class _Preview extends StatelessWidget {
  const _Preview({required this.time, required this.example});

  final String? time;
  final NotificationContent example;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'Example reminder',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.inverseSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔔 Kuber · ${time ?? 'Pick a time below'}',
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.inversePrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              example.title,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onInverseSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              example.body,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onInverseSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.emoji,
    required this.label,
    required this.time,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final String? time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.textTheme.titleMedium?.copyWith(
      color: selected ? colors.onPrimaryContainer : colors.onSurface,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color:
              selected ? colors.primaryContainer : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(label, style: style)),
                    if (time case final time?) ...[
                      const SizedBox(width: 12),
                      Text(
                        time,
                        style: style?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
