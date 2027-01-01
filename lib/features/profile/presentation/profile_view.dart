import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/profile/presentation/widgets/menu_tile.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/product/data/content.dart';
import 'package:kuber/product/data/support.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends BaseState<ProfileView, SettingsViewModel> {
  String? _version;

  @override
  void initState() {
    super.initState();
    model.loadAnalytics.execute();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  Future<void> _toggleAnalytics() async {
    await model.setAnalyticsEnabled.execute(!model.analyticsEnabled);
  }

  void _toggleTheme() => context.read<ThemeNotifier>().changeValue(
    context.isDarkMode ? AppThemes.light : AppThemes.dark,
  );

  String _ordinal(int n) {
    if (n >= 11 && n <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }

  String get _cycleLabel {
    final day = model.monthStartDay;
    final start = _ordinal(day);
    final end = day == 1 ? 'last day' : _ordinal(day - 1);
    return '$start · $start to $end';
  }

  Future<void> _pickMonthStartDay() async {
    final day = await showDialog<int>(
      context: context,
      builder:
          (context) => SimpleDialog(
            title: const Text('Month cycle'),
            children: [
              for (var d = 1; d <= 28; d++)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, d),
                  child: Text(_ordinal(d)),
                ),
            ],
          ),
    );
    if (day != null) await model.setMonthStartDay.execute(day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScaffold(
        title: 'Kuber',
        logo: const Logo(height: 48),
        child: ListView(
          padding: EdgeInsets.only(bottom: 64),
          children: [
            const MenuHeader('Account'),
            MenuTile(
              icon: '👤',
              title: 'Profile',
              onTap: () => context.push(Routes.profileUser),
            ),
            MenuTile(
              icon: '🔒',
              title: 'Security & Data',
              onTap: () => context.push(Routes.profileSecurity),
            ),
            // MenuTile(
            //   icon: '💳',
            //   title: 'Kuber Pro',
            //   onTap: () => context.push(Routes.profileSubscription),
            // ),

            const MenuHeader('Money'),
            MenuTile(
              icon: '📚',
              title: 'Categories',
              onTap: () => context.push(Routes.category),
            ),
            MenuTile(
              icon: '📅',
              title: 'Month cycle',
              subtitle: _cycleLabel,
              onTap: _pickMonthStartDay,
            ),
            // TODO: Uncomment when budget templates work.
            // const MenuTile(
            //   icon: '📊',
            //   title: 'Budget Templates',
            //   trailing: Pill(status: PillStatus.baking),
            // ),
            // TODO: Uncomment when scheduled transactions work.
            // const MenuTile(
            //   icon: '⏰',
            //   title: 'Scheduled Transactions',
            //   trailing: Pill(status: PillStatus.baking),
            // ),
            const MenuHeader('Preferences'),
            MenuTile(
              icon: context.isDarkMode ? '🌙' : '🔆',
              title: 'Dark Mode',
              trailing: Switch(
                value: context.isDarkMode,
                onChanged: (_) => _toggleTheme(),
              ),
              onTap: _toggleTheme,
            ),
            // TODO: Uncomment when language selection works.
            // const MenuTile(
            //   icon: '🌐',
            //   title: 'Language',
            //   trailing: Pill(status: PillStatus.baking),
            // ),
            MenuTile(
              icon: '🔔',
              title: 'Notifications',
              onTap: () => context.push(Routes.profileNotifications),
            ),
            // MenuTile(
            //   icon: '📈',
            //   title: 'Usage analytics',
            //   subtitle: 'Anonymous events that never include amounts',
            //   trailing: Switch(
            //     value: model.analyticsEnabled,
            //     onChanged: (_) => _toggleAnalytics(),
            //   ),
            //   onTap: _toggleAnalytics,
            // ),
            if (defaultTargetPlatform == TargetPlatform.android)
              MenuTile(
                icon: '📱',
                title: 'Home screen widget',
                subtitle: 'Pin cash expenses for one-tap logging',
                onTap: () => context.push(Routes.widgetSettings),
              ),

            const MenuHeader('Support'),
            MenuTile(
              icon: '❓',
              title: 'Help',
              onTap: () => context.push(Routes.profileHelp),
            ),
            MenuTile(
              icon: '👫️',
              title: 'Invite a friend',
              onTap:
                  () => SharePlus.instance.share(
                    ShareParams(text: Content.invite),
                  ),
            ),
            MenuTile(
              icon: '⭐',
              title: 'Rate App',
              onTap: () => launchUrl(Uri.parse(Support.playStoreUrl)),
            ),
            MenuTile(
              icon: 'ℹ️',
              title: 'About App',
              onTap: () => context.push(Routes.profileAbout),
            ),
            if (_version != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Version $_version',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
          ],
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
