import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/profile/presentation/widgets/menu_tile.dart';
import 'package:kuber/features/profile/presentation/widgets/notification_sheet.dart';
import 'package:provider/provider.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState
    extends BaseState<NotificationsView, ProfileViewModel> {
  Future<void> _openReminderSheet() {
    final settings = context.read<SettingsViewModel>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => GestureDetector(
            // Prevents dismiss when tapping on sheet
            onTap: () {},
            behavior: HitTestBehavior.opaque,
            child: DraggableScrollableSheet(
              snap: true,
              snapSizes: const [0.4, 0.7],
              expand: false,
              initialChildSize: 0.6,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              builder:
                  (context, scrollController) => ChangeNotifierProvider.value(
                    value: settings,
                    child: const NotificationSheet(),
                  ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          MenuTile(
            icon: '🔔',
            title: 'Daily Reminder',
            onTap: _openReminderSheet,
          ),
          MenuTile(
            icon: '🚨',
            title: 'Budget Alerts',
            trailing: Switch(
              value: model.budgetAlert,
              onChanged: model.setBudgetAlert.execute,
            ),
            onTap: () => model.setBudgetAlert.execute(!model.budgetAlert),
          ),
        ],
      ),
    );
  }
}
