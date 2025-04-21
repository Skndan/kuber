import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/view_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/style/button.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/view/consent/consent.service.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.widget.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:toastification/toastification.dart';

/// Created by Balaji Malathi on 4/18/2025 at 22:23.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    return BaseView<HomeViewModel>(
      onModelReady: (HomeViewModel model) async {
        model.setContext(context);
        await model.init();
      },
      builder: (context, model, child) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(onPressed: (){
            model.startSmsListener();
          }),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Center(child: Avatar(image: '').pl(16)),
            title: SvgPicture.asset(
              theme == AppThemes.light
                  ? "assets/svg/logo-lite.svg"
                  : "assets/svg/logo-dark.svg",
              height: 40,
            ),
            centerTitle: true,
            actions: [
              // IconButton(
              //     onPressed: () {
              //       model.getExpenses();
              //       model.getBalance();
              //     },
              //     icon: const Icon(SolarIconsBold.refreshCircle)),
              // IconButton(
              //   onPressed: () {
              //     model.changeTheme();
              //   },
              //   icon: theme == AppThemes.dark
              //       ? const Icon(SolarIconsBold.moonStars)
              //       : const Icon(SolarIconsBold.sunfog),
              // ),
              IconButton(
                onPressed: () {
                  RouterService.instance.pushTo(Routes.profile);
                },
                icon: const Icon(SolarIconsBold.hamburgerMenu),
              ),
            ],
          ),
          body: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Hi, Balaji Malathi👋",
                      style: context.textTheme.headlineLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ).pa(16),
                  ),
                ],
              ),
              CardWidget(funds: 1, spentToday: 1, dailyLimit: 1),
              ElevatedButton(
                onPressed:
                    model.state == ViewState.busy
                        ? null
                        : () async {
                          //read sms
                          await ConsentService.instance.requestSmsConsent();
                          await ConsentService.instance
                              .requestStoragePermission();

                          var dd =
                              await ConsentService.instance.getAllConsents();

                          if (!mounted) return;

                          // if(!Platform.isAndroid) {
                          //   return;
                          // }
                          //   showModalBottomSheet(
                          //     context: this.context,
                          //     isScrollControlled: true,
                          //     builder: (context) {
                          //       return PermissionCard(permission: 'sms');
                          //     },
                          //   ).then((value) {});
                          // } else {
                          if (dd["sms"] ?? false) {
                            // toastification.show(
                            //   style: ToastificationStyle.simple,
                            //   title: Text('✅ You have already gave SMS permission'),
                            //   autoCloseDuration: const Duration(seconds: 5),
                            // );
                          } else {
                            toastification.show(
                              style: ToastificationStyle.simple,
                              title: Text(' ❌ SMS permission is not enabled'),
                              autoCloseDuration: const Duration(seconds: 5),
                            );
                            return;
                          }

                          model.dumpFiles();
                        },
                style: ShadcnStyle.button(context),
                child:
                    model.state == ViewState.busy
                        ? SizedBox(
                          height: 24,
                          width: 24,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: context.colors.onPrimaryContainer,
                              strokeWidth: 3,
                            ),
                          ),
                        )
                        : Text("Export SMS"),
              ).phv(16, 0),
            ],
          ),
        );
      },
    );
  }
}
