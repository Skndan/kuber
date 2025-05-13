import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:kuber/product/data/notification.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/view/consent/consent.service.dart';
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
  late NotificationContent notificationContent;

  @override
  void initState() {
    // check if the time is set already
    // TODO move to database
    reminderDateTime = LocalManager.instance.getDateTime2(Pref.reminderTime);

    reminderEnabled = LocalManager.instance.getBool(Pref.reminderEnabled);

    int localReminderType = LocalManager.instance.getInt(Pref.reminderType);
    reminderType = localReminderType == 0 ? 1 : localReminderType;

    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      notificationContent = await NotificationModel().getNotificationContent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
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
            value: reminderEnabled,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onChanged: (val) {
              setState(() {
                reminderEnabled = val;
              });
              LocalManager.instance.setBool(Pref.reminderEnabled, val);

              if (val == false) {
                cancelNotification();
              }

              HapticFeedback.heavyImpact();
            },
            title: const Text('Enable Reminders'),
            subtitle: const Text('Get daily reminders to log your expenses'),
          ),
          if (reminderEnabled) ...[
            // FieldBuilder(
            //   label: 'Notification Type',
            //   child: DropdownButtonFormField<int>(
            //     value: reminderType,
            //     items:
            //         NotificationModel().notificationType
            //             .map(
            //               (n) => DropdownMenuItem(
            //                 value: n.id,
            //                 child: Text("${n.icon} ${n.name}"),
            //               ),
            //             )
            //             .toList(),
            //     onChanged: (val) async {
            //       setState(() {
            //         reminderType = val!;
            //       });
            //
            //       LocalManager.instance.setInt(Pref.reminderType, reminderType);
            //
            //       if (val == 1) {
            //         setNotification();
            //       }
            //
            //       if (val == 2) {
            //         cancelNotification();
            //       }
            //     },
            //     decoration: const InputDecoration(
            //       hintText: 'Notification Type',
            //     ),
            //   ),
            // ).phv(16, 0),
            // Spacing.vertical(16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Reminder Time", style: context.textTheme.bodyLarge,).pb(4),
                Row(
                  children: [
                    Expanded(
                      child: TimePickerSpinnerPopUp(
                        mode: CupertinoDatePickerMode.time,
                        initTime: reminderDateTime,
                        onChange: (dateTime) async {
                          reminderDateTime = dateTime;
                          LocalManager.instance.setDateTime(
                            Pref.reminderTime,
                            dateTime,
                          );

                          await setNotification();
                        },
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

  Future setNotification() async {
    if (reminderType == 2) {
      cancelNotification();
      return;
    }

    await ConsentService.instance.requestNotificationPermission();

    NotificationService.instance.scheduleDailyExpenseReminder(
      title: notificationContent.title,
      body: notificationContent.body,
      hour: reminderDateTime.hour,
      minute: reminderDateTime.minute,
    );

    NotificationService.instance.showBasicNotification(
      title: "Your notification is set",
      body: "You will be prompted on ${reminderDateTime.timeOnly()} everyday🔥",
    );
  }

  void cancelNotification() {
    NotificationService.instance.cancelExpenseReminder();
  }
}
