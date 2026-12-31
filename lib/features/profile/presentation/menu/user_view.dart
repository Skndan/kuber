import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:solar_icons/solar_icons.dart';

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

  Future<void> _signIn() async {
    await model.signIn.execute();
    if (mounted && model.signIn.error) {
      showToast('❌ Failed to sign in with Google');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        actions: [
          IconButton(
            onPressed: () {
              handleLogout();
            },
            icon: Icon(SolarIconsBold.logout_3),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: StreamBuilder<AuthUser?>(
                stream: model.authUser,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  }

                  final name = snapshot.data?.name;
                  final imageUrl = snapshot.data?.avatarUrl;

                  return userDetails(model, imageUrl: imageUrl, name: name);
                },
              ),
            ),
            // statRow(model),
            subTitle(text: "Account"),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Text(
                '☁️',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              title: Text(
                model.isSynced ? "Synced with Cloud" : "Not Synced",
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                model.isSynced
                    ? "Changes update automatically"
                    : "Toggle on to enable cloud sync",
              ),
              trailing: Switch(
                value: model.isSynced,
                onChanged: (bool value) {
                  model.isSynced = !model.isSynced;
                },
              ),
              onTap: () {
                model.isSynced = !model.isSynced;
              },
            ),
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

  Widget userDetails(
    ProfileViewModel model, {
    String? imageUrl = 'https://example.com/avatar.jpg',
    String? name = 'Guest User',
  }) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Avatar(
              imageUrl: imageUrl ?? '',
              fallbackText: 'GU',
              size: 80,
            ).pa(16),
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            //   decoration: BoxDecoration(
            //     color: Colors.green[50],
            //     borderRadius: BorderRadius.circular(20),
            //   ),
            //   child: Text(
            //     'Pro',
            //     style: context.textTheme.bodySmall?.copyWith(
            //       color: Colors.green,
            //     ),
            //   ),
            // ),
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
        (name == null)
            ? ElevatedButton(
              onPressed: model.signIn.running ? null : _signIn,
              style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(120, 40)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GoogleLogo(height: 20).pr(8),
                  Text("Sign in with Google"),
                ],
              ),
            ).pt(16)
            : TextButton(
              onPressed: model.signOut.execute,
              child: Text("Logout"),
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

  void handleLogout() {
    context.push(Routes.profileLogout);
  }
}
