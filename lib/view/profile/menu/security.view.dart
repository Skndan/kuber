import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/8/2025 at 18:47.
class SecurityView extends StatefulWidget {
  const SecurityView({super.key});

  @override
  State<SecurityView> createState() => _SecurityViewState();
}

class _SecurityViewState extends State<SecurityView> {
  bool securityEnabled = false;

  @override
  void initState() {
    securityEnabled = LocalManager.instance.getBool(Pref.securityEnabled);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Security'),
        backgroundColor:
            securityEnabled
                ? Colors.green.withOpacity(0.2)
                : Colors.red.withOpacity(0.2),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              securityEnabled
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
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
                  color: context.colors.onSurface.withOpacity(0.5),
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
                  setState(() {
                    securityEnabled = val;
                  });

                  LocalManager.instance.setBool(Pref.securityEnabled, val);
                  HapticFeedback.heavyImpact();
                },
                title: Text('Enable Fingerprint Authentication'),
                subtitle: Text(
                  'Use your fingerprint to unlock the app securely.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
