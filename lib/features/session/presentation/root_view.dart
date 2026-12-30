import 'package:kuber/features/session/presentation/shell_viewmodel.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/features/session/presentation/tab_shell.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:solar_icons/solar_icons.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:05.
class RootView extends StatefulWidget {
  const RootView({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends BaseState<RootView, ShellViewModel> {
  @override
  void initState() {
    super.initState();
    _unlock();
  }

  Future<void> _unlock() async {
    await model.unlock.execute();
    if (!mounted) return;
    if (model.unlock.result.valueOrNull == UnlockStatus.locked) {
      await _showLockDialog();
    }
  }

  Future<void> _showLockDialog() async {
    final retry = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '🔒 Kuber is locked',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Authentication is required to access the Kuber app',
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Unlock now'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (retry == true) {
      await _unlock();
    } else {
      await _showLockDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TabShell(
      location: widget.location,
      child: widget.child,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: StreamBuilder(
          stream: supabase.auth.onAuthStateChange,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            }

            final session = snapshot.data?.session;

            if (session == null) {
              return Center(child: Container());
            }

            final user = session.user;

            if (user.isAnonymous) {
              return Center(child: Container());
            }

            final imageUrl = user.userMetadata?['picture'] ?? '';

            return Center(
              child: Avatar(
                size: 36,
                imageUrl: imageUrl,
                fallbackText: '',
              ).pl(16),
            );
          },
        ),
        title: Logo(height: 36),
        actions: [
          IconButton(
            onPressed: () {
              context.push(Routes.profile);
            },
            icon: const Icon(SolarIconsBold.hamburgerMenu),
          ),
        ],
      ),
    );
  }
}
