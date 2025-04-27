import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../core/enums/app_theme.dart';

class NotificationSetting {
  final String title;
  bool isEnabled;

  NotificationSetting({required this.title, this.isEnabled = true});
}

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    return BaseView<ProfileViewModel>(
      onModelReady: (ProfileViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
            body: PageScaffold(
              title: "Profile",
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Profile Card
                  // Row(
                  //   children: [
                  //     Center(child: Avatar(image: '').phv(16, 0)),
                  //     Column(
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         Text(
                  //           'displayName',
                  //           style: Theme.of(context).textTheme.bodyLarge
                  //               ?.copyWith(fontWeight: FontWeight.w500),
                  //         ),
                  //         Text(
                  //           'email',
                  //           style: Theme.of(
                  //             context,
                  //           ).textTheme.bodyMedium?.copyWith(
                  //             color: Theme.of(
                  //               context,
                  //             ).colorScheme.onSurface.withOpacity(0.8),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 16),
                  // Change Theme
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: Icon(
                      theme == AppThemes.dark
                          ? SolarIconsBold.moon
                          : SolarIconsBold.sun,
                    ),
                    title: Text(
                      theme == AppThemes.dark ? 'Dark Mode' : 'Light Mode',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Switch(
                      value: theme == AppThemes.dark,
                      onChanged: (bool value) {
                        model.changeTheme();
                      },
                    ),
                    onTap: () {
                      model.changeTheme();
                    },
                  ),

                  // Notifications



                  // Budget
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: const Icon(SolarIconsBold.pieChart2),
                    title: Text(
                      'Budget',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      RouterService.instance.pushTo(Routes.budget);
                    },
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
