import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:time_picker_spinner_pop_up/time_picker_spinner_pop_up.dart';

/// Created by Balaji Malathi on 5/4/2025 at 18:25.
class NotificationSheet extends StatefulWidget {
  const NotificationSheet({super.key});

  @override
  State<NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState
    extends BaseState<NotificationSheet, SettingsViewModel> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          ScrollHandle(),
          Row(
            children: [
              Text(
                'Reminders',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  letterSpacing: -0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ).phv(16, 8),

          // Divider
          const Divider(height: 1),
          SwitchListTile(
            value: model.reminderEnabled,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onChanged: model.setReminderEnabled.execute,
            title: const Text('Enable Reminders'),
            subtitle: const Text('Get daily reminders to log your expenses'),
          ),
          if (model.reminderEnabled) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Reminder Time", style: context.textTheme.bodyLarge).pb(4),
                Row(
                  children: [
                    Expanded(
                      child: TimePickerSpinnerPopUp(
                        mode: CupertinoDatePickerMode.time,
                        initTime: model.reminderTime,
                        onChange: model.setReminderTime.execute,
                      ),
                    ),
                  ],
                ),
              ],
            ).phv(16, 0),
          ],
        ],
      ),
    );
  }
}
