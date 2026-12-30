import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/features/onboarding/presentation/consent_viewmodel.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

/// Created by Balaji Malathi on 4/19/2025 at 13:07.
class AnalyticsConsentView extends StatefulWidget {
  const AnalyticsConsentView({super.key});

  @override
  State<AnalyticsConsentView> createState() => _AnalyticsConsentViewState();
}

class _AnalyticsConsentViewState extends BaseState<AnalyticsConsentView, ConsentViewModel> {
  final String _markdownData = """
We're constantly working to make this app smarter, faster, and more helpful for you.

With your permission, we'd like to collect **anonymous usage data** to:

- Understand which features you use the most
- Identify issues and improve performance
- Prioritize what to build next
   """;

  bool checked = true;

  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SvgPicture.asset(
              theme == AppThemes.light
                  ? "assets/svg/kuber_light.svg"
                  : "assets/svg/kuber_dark.svg",
              height: 160,
            ).pt(24),
            Text("Track your income and expenses easily", style: Theme.of(context).textTheme.titleSmall).pb(24),
            Expanded(
              child: Image.asset("assets/image/expenses.png", height: 100, width: context.width, fit: BoxFit.cover,),
            ),
            SizedBox(
              height: context.height * 0.24,
              child: Markdown(data: _markdownData),
            ),
            InkWell(
              onTap: () {
                setState(() {
                  checked = !checked;
                });
              },
              child: Container(
                color: Theme.of(context).colorScheme.surface,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: checked,
                      onChanged: (s) {
                        setState(() {
                          checked = !checked;
                        });
                      },
                    ),
                    Expanded(
                      child: Text(
                        "Yes, I would like to share anonymous usage analytics to help improve the app experience for myself and others",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await model.save.execute(checked);
                if (context.mounted) context.push(Routes.onboarding);
              },
              child: Text("Continue"),
            ).pa(16),
          ],
        ),
      ),
    );
  }
}
