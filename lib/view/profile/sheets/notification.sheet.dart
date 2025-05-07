import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/data/notification.dart';
import 'package:time_picker_spinner_pop_up/time_picker_spinner_pop_up.dart';

/// Created by Balaji Malathi on 5/4/2025 at 18:25.
class NotificationSheet extends StatefulWidget {
  const NotificationSheet({super.key});

  @override
  State<NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends State<NotificationSheet> {
  bool reminderEnabled = false;
  int reminderType = 1;
  bool budgetAlertsEnabled = false;
  DateTime reminderDateTime = DateTime.now();

  @override
  void initState() {
    // check if the time is set already
    // TODO move to database
    reminderDateTime = LocalManager.instance.getDateTime(Pref.reminderTime);

    reminderEnabled = LocalManager.instance.getBool(Pref.reminderEnabled);

    int localReminderType = LocalManager.instance.getInt(Pref.reminderType);
    reminderType = localReminderType == 0 ? 1 : localReminderType;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daily Reminder'), actions: [

      ],),
      body: Column(
        children: [
          SwitchListTile(
            value: reminderEnabled,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onChanged: (val) {
              setState(() {
                reminderEnabled = val;
              });
              LocalManager.instance.setBool(Pref.reminderEnabled, val);
            },
            title: Text('Enable Reminder', style: context.textTheme.bodyLarge),
          ),
          if (reminderEnabled) ...[
            FieldBuilder(
              label: 'Notification Type',
              child: DropdownButtonFormField<int>(
                value: reminderType,
                items:
                    notificationType
                        .map(
                          (n) => DropdownMenuItem(
                            value: n.id,
                            child: Text("${n.icon} ${n.name}"),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  setState(() {
                    reminderType = val!;
                  });

                  LocalManager.instance.setInt(Pref.reminderType, reminderType);
                },
                decoration: const InputDecoration(
                  hintText: 'Notification Type',
                ),
              ),
            ).phv(16, 0),
            Spacing.vertical(16),
            FieldBuilder(
              label: "Reminder Time",
              child: Row(
                children: [
                  Expanded(
                    child: TimePickerSpinnerPopUp(
                      mode: CupertinoDatePickerMode.time,
                      initTime: reminderDateTime,
                      onChange: (dateTime) {
                        LocalManager.instance.setDateTime(
                          Pref.reminderTime,
                          dateTime,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ).phv(16, 0),
          ],
        ],
      ),
    );
  }
}
