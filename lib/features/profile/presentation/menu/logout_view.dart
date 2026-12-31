import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/8/2025 at 18:17.
class LogoutView extends StatefulWidget {
  const LogoutView({super.key});

  @override
  State<LogoutView> createState() => _LogoutViewState();
}

class _LogoutViewState extends BaseState<LogoutView, ProfileViewModel> {
  bool submitted = false;

  Future<void> handleSubmit() async {
    setState(() => submitted = true);
    await model.signOut.execute();
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Logout')),
      body:
          submitted
              ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.network(
                    "https://fonts.gstatic.com/s/e/notoemoji/latest/1f64f/lottie.json",
                    height: 150,
                    width: 150,
                    repeat: false,
                  ).pa(24),
                  Text(
                    'Thank You!',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'We appreciate your feedback and will use it to make Kuber even better.',
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ).phv(16, 16),
                ],
              )
              : Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Lottie.network(
                          'https://fonts.gstatic.com/s/e/notoemoji/latest/1f979/lottie.json',
                          width: context.width / 2,
                          height: context.width / 2,
                        ),
                        Text(
                          "Oh no! You're leaving...",
                          style: context.textTheme.titleSmall?.copyWith(
                            color: context.colors.onSurface.withValues(alpha: 0.5),
                          ),
                        ).pb(16),
                        Text(
                          "Are you sure?",
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: handleSubmit,
                                child: Text("Yes, Log me out"),
                              ),
                            ),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text("Nah, Just Kidding"),
                              ),
                            ),
                          ].divide(Spacing.horizontal(16)),
                        ).pa(16),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            "FAQs",
                            style: context.textTheme.titleMedium,
                          ).phv(16, 8),
                        ],
                      ),
                      ExpansionTile(
                        backgroundColor: context.colors.secondaryContainer,
                        collapsedShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        title: Text(
                          "What will happen to my data?",
                          style: TextStyle(color: colors.onSurface),
                        ),
                        expandedAlignment: Alignment.centerLeft,
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Text(
                              "Your data on this device will remain the same. Best advise is to take a backup before logging out.",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
    );
  }
}
