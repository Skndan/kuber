import 'package:flutter/material.dart';

class SetupChecklist extends StatelessWidget {
  const SetupChecklist({
    super.key,
    required this.items,
    required this.onDismiss,
  });

  final List<({String label, VoidCallback onTap})> items;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          ListTile(
            title: const Text('Finish setup'),
            trailing: IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
              tooltip: 'Dismiss',
            ),
          ),
          for (final item in items)
            ListTile(
              minVerticalPadding: 12,
              title: Text(item.label),
              onTap: item.onTap,
            ),
        ],
      ),
    );
  }
}
