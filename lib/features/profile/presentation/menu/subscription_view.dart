import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/profile/domain/purchases_repository.dart';
import 'package:kuber/features/profile/presentation/subscription_viewmodel.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:provider/provider.dart';

class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState
    extends BaseState<SubscriptionView, SubscriptionViewModel> {
  @override
  void initState() {
    super.initState();
    model.load.execute();
    context.read<AnalyticsService>().track(AnalyticsEvent.supportScreenViewed);
  }

  Future<void> _buy(StorePackage package) async {
    await model.purchase.execute(package.id);
    if (!mounted) return;
    if (model.purchase.error) {
      showToast('Purchase failed. Try again.');
    }
  }

  Future<void> _restore() async {
    await model.restore.execute();
    if (!mounted) return;
    if (model.restore.error) {
      showToast('Could not restore purchases.');
      return;
    }
    showToast(model.isPro ? 'Kuber Pro restored.' : 'No purchases to restore.');
  }

  @override
  Widget build(BuildContext context) {
    final busy = model.purchase.running || model.restore.running;

    return Scaffold(
      appBar: AppBar(title: const Text('Kuber Pro')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            model.isPro ? 'Your plan: Kuber Pro' : 'Your plan: Free',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            model.isPro
                ? 'Thanks for supporting Kuber.'
                : 'Yearly or lifetime. Every feature stays available either way.',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          if (model.load.running)
            const Center(child: CircularProgressIndicator())
          else if (model.load.error)
            Text(
              'Could not load plans. Check your connection and try again.',
              style: context.textTheme.bodyMedium,
            )
          else
            ...model.packages.map(
              (package) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  tileColor: context.colors.secondaryContainer.withValues(
                    alpha: 0.5,
                  ),
                  title: Text(package.title),
                  subtitle: Text(package.priceString),
                  trailing:
                      model.isPro
                          ? const Text('Active')
                          : FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(72, 40),
                            ),
                            onPressed: busy ? null : () => _buy(package),
                            child: const Text('Buy'),
                          ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: busy ? null : _restore,
            child: const Text('Restore purchases'),
          ),
        ],
      ),
    );
  }
}
