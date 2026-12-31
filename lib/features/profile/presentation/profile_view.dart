import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/profile/presentation/feedback_viewmodel.dart';
import 'package:kuber/features/profile/presentation/widgets/rate_app_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/product/data/content.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:kuber/features/profile/presentation/widgets/notification_sheet.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:kuber/core/enums/app_theme.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends BaseState<ProfileView, ProfileViewModel> {
  void _toggleTheme() => context.read<ThemeNotifier>().changeValue(
    context.isDarkMode ? AppThemes.light : AppThemes.dark,
  );

  Future<void> _showRateUs() {
    final feedback = context.read<FeedbackViewModel>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => ChangeNotifierProvider.value(
            value: feedback,
            child: DraggableScrollableSheet(
              snap: true,
              snapSizes: const [0.4, 0.7],
              expand: false,
              initialChildSize: 0.8,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              builder:
                  (context, scrollController) =>
                      RateAppBottomSheet(controller: scrollController),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScaffold(
        title: "Kuber",
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            subTitle(text: "Account"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '👤',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Profile',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                // RouterService.instance.pushTo(Routes.budget);
                context.push(Routes.profileUser);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '🔒',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Security',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                // RouterService.instance.pushTo(Routes.budget);
                context.push(Routes.profileSecurity);
              },
            ),
            // ListTile(
            //   shape: RoundedRectangleBorder(
            //     borderRadius: BorderRadius.circular(16),
            //   ),
            //   leading: Text(
            //     '💳',
            //     style: Theme.of(context).textTheme.titleMedium,
            //   ),
            //   title: Text(
            //     'Subscription',
            //     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            //       fontWeight: FontWeight.w500,
            //     ),
            //   ),
            //   trailing: Icon(Icons.chevron_right_rounded),
            //   onTap: () {
            //     // RouterService.instance.pushTo(Routes.budget);
            //     Navigator.push(
            //       context,
            //       Route(
            //         builder: (context) => SubscriptionView(),
            //       ),
            //     );
            //   },
            // ),
            // Change Theme
            subTitle(text: "Appearance"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                !context.isDarkMode ? '🌙' : '🔆',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                !context.isDarkMode ? 'Dark Mode' : 'Light Mode',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Switch(
                value: context.isDarkMode,
                onChanged: (bool value) {
                  _toggleTheme();
                },
              ),
              onTap: () {
                _toggleTheme();
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '🌐',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Language',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Pill(status: PillStatus.baking),
              onTap: null,
            ),

            // Planning
            subTitle(text: "Planning"),
            // Budget
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '📚',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Category',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                context.push(Routes.category);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '📊',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Budget Templates',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Pill(status: PillStatus.baking),
              onTap: () {
                // RouterService.instance.pushTo(Routes.budget);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '⏰',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Scheduled Transactions',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Pill(status: PillStatus.baking),
              onTap: null,
            ),

            // Notifications
            subTitle(text: "Notifications"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '🔔',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Daily Reminder',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final settings = context.read<SettingsViewModel>();
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) {
                    return GestureDetector(
                      onTap: () {},
                      // Prevents dismiss when tapping on sheet
                      behavior: HitTestBehavior.opaque,
                      child: DraggableScrollableSheet(
                        snap: true,
                        // Snap to initial size when released
                        snapSizes: const [0.4, 0.7],
                        // Snap points
                        expand: false,
                        initialChildSize: 0.6,
                        minChildSize: 0.3,
                        maxChildSize: 0.9,
                        builder: (context, scrollController) {
                          return ChangeNotifierProvider.value(
                            value: settings,
                            child: const NotificationSheet(),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '🚨',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Budget Alerts',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Switch(
                value: model.budgetAlert,
                onChanged: (bool value) {
                  model.setBudgetAlert.execute(value);
                },
              ),
              onTap: () {
                model.setBudgetAlert.execute(!model.budgetAlert);
              },
            ),
            subTitle(text: "More"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '⚙️',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Settings',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                context.push(Routes.profileSettings);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '👫️',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Invite a friend',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                SharePlus.instance.share(ShareParams(text: Content.invite));
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '⭐',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Rate App',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                _showRateUs();
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '📋',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Feedback',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                context.push(Routes.profileFeedback);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '❓',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'FAQs',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                context.push(Routes.profileFaq);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                'ℹ️',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'About App',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Icon(Icons.chevron_right_rounded),
              onTap: () {
                context.push(Routes.profileAbout);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget subTitle({required String text}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

enum PillStatus { inprogress, completed, failed, free, pro, baking }

class Pill extends StatelessWidget {
  final PillStatus status;

  const Pill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (status) {
      case PillStatus.inprogress:
        label = "In Progress";
        color = Colors.orange;
        break;
      case PillStatus.baking:
        label = "Baking";
        color = Colors.orange;
        break;
      case PillStatus.completed:
        label = "Completed";
        color = Colors.green;
        break;
      case PillStatus.failed:
        label = "Failed";
        color = Colors.red;
        break;
      case PillStatus.free:
        label = "Free";
        color = Colors.blueGrey[600]!;
        break;
      case PillStatus.pro:
        label = "Pro";
        color = Colors.green[600]!;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: context.textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
