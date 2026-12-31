import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/profile/presentation/widgets/danger_zone_card.dart';
import 'package:kuber/product/data/settings.dart';
import 'package:url_launcher/url_launcher.dart';

/// Created by Balaji Malathi on 5/4/2025 at 14:58.
class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends BaseState<SettingsView, SettingsViewModel> {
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
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          subTitle(text: "Planning", context: context),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Text('📅', style: Theme.of(context).textTheme.titleMedium),
            title: Text(
              'Month cycle',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(_cycleLabel),
            trailing: Icon(Icons.chevron_right_rounded),
            onTap: _pickMonthStartDay,
          ),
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
