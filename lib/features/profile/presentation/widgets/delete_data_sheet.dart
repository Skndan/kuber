import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:lottie/lottie.dart';

/// Asks the user to confirm wiping every record stored on this device.
class DeleteDataSheet extends StatelessWidget {
  const DeleteDataSheet({super.key});

  static const lottieUrl =
      'https://fonts.gstatic.com/s/e/notoemoji/latest/1f4a3/lottie.json';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ScrollHandle(),
              Lottie.network(
                lottieUrl,
                width: 120,
                height: 120,
                errorBuilder:
                    (context, error, stackTrace) =>
                        const Text('💣', style: TextStyle(fontSize: 64)),
              ),
              const SizedBox(height: 8),
              Text(
                'Delete local data?',
                style: context.textTheme.headlineSmall?.copyWith(
                  letterSpacing: -0.8,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'All the data stored on this device will be deleted.',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onError,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
