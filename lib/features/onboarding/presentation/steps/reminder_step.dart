import 'package:flutter/material.dart';

class ReminderStep extends StatelessWidget {
  const ReminderStep({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final ({int hour, int minute})? selected;
  final ValueChanged<({int hour, int minute})> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'When should we remind you?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text('A missed day makes your budget look better than it is.'),
        const SizedBox(height: 16),
        for (final option in const [
          (label: '1 PM', hour: 13),
          (label: '7 PM', hour: 19),
          (label: '9 PM', hour: 21),
        ])
          ListTile(
            minVerticalPadding: 12,
            title: Text(option.label),
            selected: selected?.hour == option.hour,
            onTap: () => onPick((hour: option.hour, minute: 0)),
          ),
        ListTile(
          minVerticalPadding: 12,
          title: const Text('Custom'),
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: const TimeOfDay(hour: 19, minute: 0),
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
