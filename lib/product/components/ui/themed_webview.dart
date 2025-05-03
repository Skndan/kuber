import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

/// Created by Balaji Malathi on 4/29/2025 at 15:15.
class ThemedWebView extends StatefulWidget {
  final String url;
  const ThemedWebView({super.key, this.url = 'assets/html/radical-stacked.html'});

  @override
  State<ThemedWebView> createState() => _ThemedWebViewState();
}

class _ThemedWebViewState extends State<ThemedWebView> {
  InAppWebViewController? _controller;
  String? _currentTheme;

  bool _isLoaded = false;

  @override
  Widget build(BuildContext context) {
    // final theme = context.watch<ThemeNotifier>().currentThemeEnum;
    //
    // // Compare theme and reload HTML if it changed
    // if (_currentTheme != null && _currentTheme != theme.name) {
    //   _controller.loadFile(assetFilePath: "assets/html/pie-legend.html");
    // }
    // _currentTheme = theme.name;
    //
    // return InAppWebView(
    //   initialFile: "assets/html/pie-legend.html",
    //   onWebViewCreated: (controller) async {
    //     _controller = controller;
    //
    //     print("onWebViewCreated => setTheme('$_currentTheme');");
    //     await controller.evaluateJavascript(
    //       source: "window.setTheme('$_currentTheme');",
    //     );
    //
    //   },
    //   onLoadStop: (controller, url) async {
    //     // Re-apply theme after load
    //     print("onLoadStop => setTheme('$_currentTheme');");
    //     await controller.evaluateJavascript(
    //       source: "window.setTheme('$_currentTheme');",
    //     );
    //   },
    // );

     void updateTheme(AppThemes theme) {
      final themeString = theme == AppThemes.dark ? "dark" : "light";

      if(_controller == null) {
        return;
      }
      _controller!.evaluateJavascript(
        source: "window.setTheme('$themeString');",
      );
    }

    return AnimatedOpacity(
      opacity: _isLoaded ? 1.0 : 0.0,
      duration: Duration(milliseconds: 500),
      child: Consumer<ThemeNotifier>(
        builder: (context, themeNotifier, _) {

          final theme = themeNotifier.currentThemeEnum;
          final themeString = theme == AppThemes.dark ? "dark" : "light";

          // This ensures that on rebuild (due to theme change), we push new theme into webview
          WidgetsBinding.instance.addPostFrameCallback((_) {
            updateTheme(theme);
          });

          return InAppWebView(
            initialFile: widget.url,
            onWebViewCreated: (controller) async {
              _controller = controller;
              await controller.evaluateJavascript(
                source: "window.setTheme('$themeString');",
              );
            },
            onLoadStop: (controller, url) async {
              await controller.evaluateJavascript(
                source: "window.setTheme('$themeString');",
              );
              setState(() {
                _isLoaded = true;
              });
            },
          ).phv(16, 0);
        },
      ),
    );
  }
}
