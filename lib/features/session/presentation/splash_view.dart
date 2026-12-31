import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/features/session/presentation/splash_viewmodel.dart';
import 'package:kuber/product/components/motion/coin_fall.dart';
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
    if (model.startSession.completed) context.go(Routes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -120,
            child: Image.asset(
              context.isDarkMode
                  ? "assets/image/dark.png"
                  : "assets/image/light.png",
              height: context.height * 0.5,
              width: context.width,
            ),
          ),
          SafeArea(
            child: SizedBox(
              width: context.width,
              height: context.height,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SvgPicture.asset(
                      context.isDarkMode
                          ? "assets/svg/kuber_dark.svg"
                          : "assets/svg/kuber_light.svg",
                      height: 160,
                    ).pt(200),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // SvgPicture.asset(
                          //   "assets/svg/union.svg",
                          //   height: 200,
                          // ),
                          const SizedBox(
                            height: 200,
                            child: CoinFall(scene: CoinScene.catchCoins),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: model.startSession.running ? null : _start,
                      child: Text("Start Now"),
                    ),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: Theme.of(context).textTheme.labelLarge,
                        children: [
                          const TextSpan(text: "By continuing you accept the "),
                          TextSpan(
                            text: "Privacy Policy",
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                            recognizer:
                                TapGestureRecognizer()
                                  ..onTap = () {
                                    launchUrl(
                                      Uri.parse(
                                        "https://yourdomain.com/privacy",
                                      ),
                                    );
                                  },
                          ),
                          const TextSpan(text: " and the "),
                          TextSpan(
                            text: "Terms & Conditions",
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                            recognizer:
                                TapGestureRecognizer()
                                  ..onTap = () {
                                    launchUrl(
                                      Uri.parse("https://yourdomain.com/terms"),
                                    );
                                  },
                          ),
                          const TextSpan(text: "."),
                        ],
                      ),
                    ).pb(8),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
