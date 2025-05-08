import 'package:flutter/material.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/enums.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/db/db.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/8/2025 at 18:05.
class SubscriptionCta extends StatefulWidget {
  const SubscriptionCta({super.key});

  @override
  State<SubscriptionCta> createState() => _SubscriptionCtaState();
}

class _SubscriptionCtaState extends State<SubscriptionCta> {

  bool isPaid = true;


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {

      int uid = int.parse(LocalManager.instance.getString(Pref.uid));
      var user = await db.user.get(uid);

      if(user == null) {
        return;
      }

      setState(() {
        isPaid = user.isPaid;
      });

    });
  }

  @override
  Widget build(BuildContext context) {
    return isPaid ? const SizedBox.shrink() : Padding(
      padding: context.paddingHighAll,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {

        },
        child: Container(
          padding: context.paddingHighAll,
          decoration: BoxDecoration(
            color: context.colors.secondaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Lottie.network(
                          'https://fonts.gstatic.com/s/e/notoemoji/latest/1f31f/lottie.json',
                          height: 20,
                          width: 20,
                        ).pr(8),
                        Text(
                          "Unlock Premium Features",
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ).pb(8),
                    Text(
                      "Take control of your finances and start saving today!",
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
