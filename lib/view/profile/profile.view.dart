import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/product/data/content.dart';
import 'package:kuber/view/category/category.view.dart';
import 'package:kuber/view/profile/menu/about.view.dart';
import 'package:kuber/view/profile/menu/faq.view.dart';
import 'package:kuber/view/profile/menu/feedback.view.dart';
import 'package:kuber/view/profile/menu/settings.view.dart';
import 'package:kuber/view/profile/menu/subscription.view.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/profile/sheets/notification.sheet.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/enums/app_theme.dart';
import 'menu/security.view.dart';
import 'menu/user.view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  Widget build(BuildContext context) {
    return BaseView<ProfileViewModel>(
      onModelReady: (ProfileViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // RouterService.instance.pushTo(Routes.budget);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => UserView()),
                      );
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      // RouterService.instance.pushTo(Routes.budget);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SecurityView()),
                      );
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
                  //       MaterialPageRoute(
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Switch(
                      value: context.isDarkMode,
                      onChanged: (bool value) {
                        model.changeTheme();
                      },
                    ),
                    onTap: () {
                      model.changeTheme();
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryView()));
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () async {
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
                                return NotificationSheet();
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Switch(
                      value: model.budgetAlert,
                      onChanged: (bool value) {
                        model.changeBudgetAlert(value);
                      },
                    ),
                    onTap: () {
                      model.changeBudgetAlert(!model.budgetAlert);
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SettingsView()),
                      );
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      SharePlus.instance.share(
                        ShareParams(text: Content.invite),
                      );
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      model.showRateUs();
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) {
                            return FeedbackView();
                          },
                          fullscreenDialog: true,
                        ),
                      );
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => FaqsView()),
                      );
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) {
                            return AboutView();
                          },
                          fullscreenDialog: true,
                        ),
                      );
                    },
                  ),
                ],
              ),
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
          color: context.colors.onSurface.withOpacity(0.5),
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
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: context.textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
