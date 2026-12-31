import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:kuber/core/command/result.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 5/9/2025 at 15:44.

class DangerZoneCard extends StatelessWidget {
  const DangerZoneCard({super.key});

  void _showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text(
            content,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                onConfirm();
              },
              child: const Text('OK', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteLocalData(BuildContext context) async {
    final command = context.read<SettingsViewModel>().deleteLocalData;
    await command.execute();
    if (command.completed) {
      showToast("✅ Local data deleted");
      if (context.mounted) context.go(Routes.root);
    } else if (command.error) {
      showToast("❌ Failed to delete local data");
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final command = context.read<SettingsViewModel>().deleteAccount;
    await command.execute();
    switch (command.result) {
      case Ok():
        showToast(
          "Account deleted. Contact support to fully remove credentials.",
        );
      case Error(error: NotSignedInException()):
        showToast("❌ No user logged in");
      case Error():
        showToast("❌ Failed to delete account");
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: GradientBoxBorder(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.red[600]!, Colors.red[400]!],
          ),
          width: 1,
        ),
      ),
      margin: EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          subTitle(text: "Danger Zone", context: context),
          ListTile(
            title: const Text('Delete Local Data'),
            subtitle: const Text('Removes all saved data on this device'),
            trailing: const Icon(Icons.chevron_right),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onTap:
                () => _showConfirmationDialog(
                  context: context,
                  title: 'Delete Local Data?',
                  content: 'This will delete all locally stored data. Proceed?',
                  onConfirm: () => _deleteLocalData(context),
                ),
          ),
          ListTile(
            title: const Text('Delete Account'),
            subtitle: const Text('Removes your Supabase account and data'),
            trailing: const Icon(Icons.chevron_right),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onTap:
                () => _showConfirmationDialog(
                  context: context,
                  title: 'Delete Account?',
                  content:
                      'This will sign you out and delete your cloud data. Continue?',
                  onConfirm: () => _deleteAccount(context),
                ),
          ),
        ],
      ),
    );
  }

  Widget subTitle({required String text, required BuildContext context}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.error.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
