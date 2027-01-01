import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/features/profile/presentation/widgets/danger_zone_card.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/8/2025 at 18:47.
class SecurityView extends StatefulWidget {
  const SecurityView({super.key});

  @override
  State<SecurityView> createState() => _SecurityViewState();
}

class _SecurityViewState extends BaseState<SecurityView, SettingsViewModel> {
  bool get securityEnabled => model.appLock;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Security & Data'),
        backgroundColor:
            securityEnabled
                ? Colors.green.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.2),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              securityEnabled
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2),
              Colors.transparent,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                'Fingerprint Authentication',
                style: context.textTheme.titleLarge,
              ).pb(8),
              Text(
                'Protect your account with your fingerprint.',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colors.onSurface.withValues(alpha: 0.5),
                ),
              ),
              Lottie.network(
                'https://fonts.gstatic.com/s/e/notoemoji/latest/1fac6/lottie.json',
                width: context.width / 2,
                height: context.width / 2,
              ).phv(0, 24),
              SwitchListTile(
                value: securityEnabled,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onChanged: (val) {
                  model.setAppLock.execute(val);
                  HapticFeedback.heavyImpact();
                },
                title: Text('Enable Fingerprint Authentication'),
                subtitle: Text(
                  'Use your fingerprint to unlock the app securely.',
                ),
              ),
              const DangerZoneCard().phv(16, 24),
            ],
          ),
        ),
      ),
    );
  }
}
