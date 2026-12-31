import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft_repository.dart';
import 'package:kuber/features/session/presentation/splash_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Created by Balaji Malathi on 4/18/2025 at 20:58.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends BaseState<SplashView, SplashViewModel> {
  Future<void> _start() async {
    await model.startSession.execute();
    if (!mounted) return;
    if (!model.startSession.completed) return;
    final drafts = context.read<OnboardingDraftRepository>();
    final draft = drafts.load();
    if (draft.step == OnboardingStep.welcome && !draft.quizOnly) {
      draft.step = OnboardingStep.persona;
      await drafts.save(draft);
    }
    if (mounted) context.go(Routes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SvgPicture.asset(
                  context.isDarkMode
                      ? 'assets/svg/kuber_dark.svg'
                      : 'assets/svg/kuber_light.svg',
                  height: 56,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                    decoration: BoxDecoration(
                      color: context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Where did last month's money go?",
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                            height: 1.1,
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'A few questions, then a plan and a first expense. Everything stays on your phone.',
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: model.startSession.running ? null : _start,
                child: const Text('Build my plan'),
              ),
              const SizedBox(height: 12),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: Theme.of(context).textTheme.labelLarge,
                  children: [
                    const TextSpan(text: 'By continuing you accept the '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                      recognizer:
                          TapGestureRecognizer()
                            ..onTap = () {
                              launchUrl(
                                Uri.parse(
                                  'https://skndan.com/kuber/privacy-policy',
                                ),
                              );
                            },
                    ),
                    const TextSpan(text: ' and the '),
                    TextSpan(
                      text: 'Terms & Conditions',
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                      recognizer:
                          TapGestureRecognizer()
                            ..onTap = () {
                              launchUrl(
                                Uri.parse('https://yourdomain.com/terms'),
                              );
                            },
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
