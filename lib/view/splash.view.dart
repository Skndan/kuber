import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/style/button.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:provider/provider.dart';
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
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    return BaseView<SplashViewModel>(
      onModelReady: (SplashViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
            body: SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: -100,
                    child: Image.asset(
                      "assets/image/expenses.png",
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
                            theme == AppThemes.light
                                ? "assets/svg/kuber_light.svg"
                                : "assets/svg/kuber_dark.svg",
                            height: 160,
                          ).pt(160),
                          Expanded(
                            child: SvgPicture.asset(
                              "assets/svg/union.svg",
                              height: 200,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              model.initializeUserSession();
                            },
                            style: ShadcnStyle.button(context),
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
          ),
    );
  }
}
