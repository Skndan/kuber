import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/features/profile/presentation/widgets/menu_tile.dart';
import 'package:kuber/product/data/settings.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          MenuTile(
            icon: '❓',
            title: 'FAQs',
            onTap: () => context.push(Routes.profileFaq),
          ),
          MenuTile(
            icon: '📋',
            title: 'Feedback',
            onTap: () => context.push(Routes.profileFeedback),
          ),
          MenuTile(
            icon: '📞',
            title: 'Contact Us',
            onTap: () => launchUrl(Uri.parse(Settings.contactUrl)),
          ),
        ],
      ),
    );
  }
}
