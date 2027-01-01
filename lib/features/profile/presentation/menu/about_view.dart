import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/features/profile/presentation/widgets/menu_tile.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/data/about.dart';
import 'package:kuber/product/data/settings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Created by Balaji Malathi on 5/3/2025 at 21:18.
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.secondaryContainer,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(Icons.close, color: colors.onSecondaryContainer),
        ),
      ),
      body: ListView(
        children: [
          Container(
            color: colors.secondaryContainer,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: Logo(height: 112, text: true)),
                ),
                Text(
                  'Smart Expense Tracker',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FutureBuilder<PackageInfo>(
                            future: PackageInfo.fromPlatform(),
                            builder:
                                (context, snapshot) => _infoCard(
                                  context,
                                  title: 'Version',
                                  value: snapshot.data?.version ?? '',
                                ),
                          ),
                        ),
                        Expanded(
                          child: _infoCard(
                            context,
                            title: 'Released',
                            value: appInfo.releaseDate,
                          ),
                        ),
                      ].divide(Spacing.horizontal(16)),
                    ),
                    const SizedBox(height: 16),
                    _infoCard(
                      context,
                      title: 'Developer',
                      value: appInfo.developer,
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () {
                        launchUrl(Uri.parse(appInfo.website));
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: colors.secondaryContainer.withValues(alpha: 0.3),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Website",
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurface.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ).pb(8),
                                  Text(
                                    appInfo.website,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              MenuTile(
                icon: '📜',
                title: 'Terms',
                onTap: () => launchUrl(Uri.parse(Settings.termsUrl)),
              ),
              MenuTile(
                icon: '⚔️',
                title: 'Privacy Policy',
                onTap: () => launchUrl(Uri.parse(Settings.privacyUrl)),
              ),
              Divider(),
              Column(
                children: [
                  Text(
                    'Connect with us',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ).phv(16, 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children:
                        socialLinks
                            .map(
                              (link) => IconButton(
                                onPressed: () => launchUrl(Uri.parse(link.url)),
                                icon: Icon(link.icon, color: colors.onSurface),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: colors.outline),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ],
              ).phv(24, 0),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '©2025 Skndan, Inc. All rights reserved.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: colors.secondaryContainer.withValues(alpha: 0.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.5),
            ),
          ).pb(8),
          Text(
            value,
            style: textTheme.bodyLarge?.copyWith(color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}
