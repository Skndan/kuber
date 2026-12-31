import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';

import 'package:kuber/features/profile/presentation/profile_view.dart';

/// Created by Balaji Malathi on 5/7/2025 at 22:02.
class UserView extends StatefulWidget {
  const UserView({super.key});

  @override
  State<UserView> createState() => _UserViewState();
}

class _UserViewState extends BaseState<UserView, ProfileViewModel> {
  @override
  void initState() {
    super.initState();
    model.load.execute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: userDetails(model)),
            subTitle(text: "Account"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '🪙',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                'Currency',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              trailing: Pill(status: PillStatus.baking),
              onTap: null,
            ),
          ],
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
          color: context.colors.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget userDetails(ProfileViewModel model) {
    final name = model.user?.name;
    final imageUrl = model.user?.avatarUrl ?? '';
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Avatar(
              imageUrl: imageUrl,
              fallbackText: (name == null || name.isEmpty) ? 'GU' : name[0],
              size: 80,
            ).pa(16),
          ],
        ).pb(16),
        Text(
          name ?? 'Guest User',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          "Member since ${model.user?.createdAt.toMMMddyyyy()}",
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget statRow(ProfileViewModel model) {
    return Row(
      children: [
        statCard(model, icon: '🎂', title: 'Account Age', value: '0 days'),
        statCard(model, icon: '📱', title: 'Devices', value: '1 device'),
        statCard(model, icon: '🥸', title: 'Status', value: 'Anonymous'),
      ].divide(Spacing.horizontal(16)),
    ).phv(16, 16);
  }

  Widget statCard(
    ProfileViewModel model, {
    required String title,
    required String value,
    required String icon,
  }) {
    return Expanded(
      child: Container(
        padding: context.paddingNormalAll,
        decoration: BoxDecoration(
          color: context.colors.secondaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              padding: context.paddingNormalAll,
              decoration: BoxDecoration(
                color: context.colors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Text(icon, style: context.textTheme.titleLarge),
            ).pb(24),
            Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ).pb(4),
            Text(
              title,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
