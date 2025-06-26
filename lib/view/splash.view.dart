import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

/// Created by Balaji Malathi on 4/18/2025 at 20:58.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return BaseView<SplashViewModel>(
      onModelReady: (SplashViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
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
                SizedBox(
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
                              Lottie.network(
                                'https://fonts.gstatic.com/s/e/notoemoji/latest/2728/lottie.json',
                                height: 200,
                              ).pr(8),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            model.initializeUserSession();
                          },
                          child: Text("Start Now"),
                        ),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: Theme.of(context).textTheme.labelLarge,
                            children: [
                              const TextSpan(
                                text: "By continuing you accept the ",
                              ),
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
                                          Uri.parse(
                                            "https://yourdomain.com/terms",
                                          ),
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
              ],
            ),
          ),
    );
  }
}
