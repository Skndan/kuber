import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:lottie/lottie.dart';
import 'package:toastification/toastification.dart';

/// Created by Balaji Malathi on 5/3/2025 at 18:33.
class RateAppBottomSheet extends StatefulWidget {
  final ScrollController controller;

  const RateAppBottomSheet({super.key, required this.controller});

  @override
  State<RateAppBottomSheet> createState() => _RateAppBottomSheetState();
}

class _RateAppBottomSheetState extends State<RateAppBottomSheet> {
  int rating = 2;
  String feedback = '';
  bool submitted = false;

  Future handleSubmit() async {
    debugPrint('Rating: $rating, Feedback: $feedback');
    setState(() {
      submitted = true;
    });

    await submitRating(feedback: feedback, rating: rating);

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          rating = 2;
          feedback = '';
          submitted = false;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    var lottie = [
      "https://fonts.gstatic.com/s/e/notoemoji/latest/1f641/lottie.json",
      "https://fonts.gstatic.com/s/e/notoemoji/latest/1f603/lottie.json",
      "https://fonts.gstatic.com/s/e/notoemoji/latest/1f929/lottie.json",
    ];

    final sWidth = context.width * 0.18;
    final bWidth = context.width * 0.25;

    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          children: [
            // Drag handle
            ScrollHandle(),
            Row(
              children: [
                Text(
                  'Rate Kuber',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    letterSpacing: -0.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ).phv(16, 8),

            // Divider
            const Divider(height: 1),

            SingleChildScrollView(
              controller: widget.controller,
              child:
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
                              color: colors.onSurface.withOpacity(0.7),
                            ),
                            textAlign: TextAlign.center,
                          ).phv(16, 16),
                        ],
                      )
                      : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'How would you rate your experience?',
                            style: textTheme.bodyLarge?.copyWith(
                              color: colors.onSurface,
                            ),
                          ).pa(16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (index) {
                              final starValue = index + 1;
                              return Container(
                                foregroundDecoration: BoxDecoration(
                                  color:
                                      ((rating - 1) == index)
                                          ? null
                                          : Colors.grey,
                                  backgroundBlendMode:
                                      ((rating - 1) == index)
                                          ? null
                                          : BlendMode.saturation,
                                ),
                                child: GestureDetector(
                                  onTap:
                                      () => setState(() => rating = starValue),
                                  child: Lottie.network(
                                    lottie[index],
                                    height:
                                        ((rating - 1) == index)
                                            ? bWidth
                                            : sWidth,
                                    width:
                                        ((rating - 1) == index)
                                            ? bWidth
                                            : sWidth,
                                    animate:
                                        ((rating - 1) == index) ? true : false,
                                  ),
                                ),
                              );
                            }).divide(Spacing.horizontal(16)),
                          ),
                          if (rating != 3) ...[
                            FieldBuilder(
                              label: "Tell us how we can improve",
                              child: TextField(
                                onChanged:
                                    (val) => setState(() => feedback = val),
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText:
                                      'Your feedback is valuable to us...',
                                ),
                              ),
                            ).pa(16),
                          ],
                          if (rating > 1) ...[
                            Container(
                              decoration: BoxDecoration(
                                color: colors.secondaryContainer,
                                borderRadius: BorderRadius.circular(10),
                                border: GradientBoxBorder(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      context.colors.outline,
                                      context.colors.outlineVariant,
                                    ],
                                  ),
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.all(16),
                              margin: EdgeInsets.fromLTRB(
                                16,
                                rating > 2 ? 16 : 0,
                                16,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '🌟 Love Kuber?',
                                    style: textTheme.titleMedium,
                                  ).pb(4),
                                  Text(
                                    'Please consider rating us on the App Store. It really helps!',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurface.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: handleSubmit,
                              child: const Text('Submit'),
                            ).phv(16, rating >= 2 ? 16 : 0),
                          ),
                        ],
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitRating({
    required int rating,
    required String feedback,
  }) async {
    await supabase.from('rating').insert({
      'rating': rating,
      'feedback': feedback,
      'created_at': DateTime.now().toIso8601String(),
    });

    // toastification.show(
    //   style: ToastificationStyle.simple,
    //   title: Text("🙏 Thanks for your ra"),
    //   autoCloseDuration: const Duration(seconds: 3),
    // );
    //
    // if (!mounted) {
    //   return;
    // }
    // Navigator.of(context).pop();
  }
}
