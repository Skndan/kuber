import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/style/button.dart';
import 'package:kuber/product/components/ui/spacing.dart';

/// Created by Balaji Malathi on 4/20/2025 at 11:52.

class PermissionCard extends StatefulWidget {
  final String permission;

  const PermissionCard({super.key, required this.permission});

  @override
  State<PermissionCard> createState() => _PermissionCardState();
}

class _PermissionCardState extends State<PermissionCard> {






  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(color: context.colors.surface),
        child: Column(
          children: [
            const SizedBox(height: 36),
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ).phv(8, 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        "assets/svg/union.svg",
                        height: 200,
                      ).phv(0, 24),
                      Column(
                        children: [
                          Text(
                            "Why we need your Location",
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            "Enhance transaction tagging and travel insights.",
                            style:
                                Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(),
                            textAlign: TextAlign.center,
                          ),
                        ].divide(Spacing.vertical(8)),
                      ),

                      Text(
                        "Used to detect travel-related expenses and tag locations for better financial reports. Your precise location is not stored or shared. This is optional and can be disabled anytime.",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      ElevatedButton(
                        onPressed: () {},
                        style: ShadcnStyle.button(context),
                        child: Text("Ok"),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ShadcnStyle.outline(context),
                        child: Text("May be later"),
                      ),
                    ].divide(Spacing.vertical(16)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PermissionContent {
  final String key;
  final PermissionInfo info;

  PermissionContent({required this.key, required this.info});
}

class PermissionInfo {
  final String title;
  final String subtitle;
  final String caption;

  PermissionInfo({
    required this.title,
    required this.subtitle,
    required this.caption,
  });
}
