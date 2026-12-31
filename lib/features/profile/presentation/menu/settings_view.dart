import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/profile/presentation/widgets/danger_zone_card.dart';
import 'package:kuber/product/data/settings.dart';
import 'package:url_launcher/url_launcher.dart';

/// Created by Balaji Malathi on 5/4/2025 at 14:58.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Planning
          subTitle(text: "More", context: context),
          // Terms
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Text('📜', style: Theme.of(context).textTheme.titleMedium),
            title: Text(
              'Terms',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            trailing: Icon(Icons.chevron_right_rounded),
            onTap: () {
              launchUrl(Uri.parse(Settings.termsUrl));
            },
          ),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Text('⚔️', style: Theme.of(context).textTheme.titleMedium),
            title: Text(
              'Privacy Policy',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            trailing: Icon(Icons.chevron_right_rounded),
            onTap: () {
              launchUrl(Uri.parse(Settings.privacyUrl));
            },
          ),

          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Text('📞', style: Theme.of(context).textTheme.titleMedium),
            title: Text(
              'Contact Us',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            trailing: Icon(Icons.chevron_right_rounded),
            onTap: () {
              launchUrl(Uri.parse(Settings.contactUrl));
            },
          ),
          // Danger Zone
          DangerZoneCard(),
        ],
      ),
    );
  }

  Widget subTitle({required String text, required BuildContext context}) {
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
