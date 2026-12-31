import 'package:flutter/material.dart';

class MissedDaysNote extends StatelessWidget {
  const MissedDaysNote({
    super.key,
    required this.since,
    required this.onLog,
    required this.onSpentNothing,
    required this.onDismiss,
  });

  final String since;
  final VoidCallback onLog;
  final VoidCallback onSpentNothing;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nothing logged since $since. Your budget may look better than it is.',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onLog,
                  child: const Text('Log an expense'),
                ),
                TextButton(
                  onPressed: onSpentNothing,
                  child: const Text('I spent nothing'),
                ),
                TextButton(onPressed: onDismiss, child: const Text('Dismiss')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
