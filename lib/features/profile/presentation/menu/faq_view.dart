import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/data/faq.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class FaqsView extends StatefulWidget {
  const FaqsView({super.key});

  @override
  State<FaqsView> createState() => _FaqsViewState();
}

class _FaqsViewState extends State<FaqsView> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredFaqs =
        faqs
            .where(
              (faq) =>
                  faq['question']!.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  faq['answer']!.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ),
            )
            .toList();

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('FAQs')),
      body: Column(
        children: [
          Text(
            'Find answers to common questions about using Kuber',
            style: context.textTheme.titleSmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ).phv(16, 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FieldBuilder(
                    label: 'Search',
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search FAQs...',
                        fillColor: colorScheme.surfaceContainerHighest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                    ),
                  ).phv(16, 0),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      // color: context.colors.onPrimaryFixed,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (filteredFaqs.isEmpty)
                          Column(
                            children: [
                              CircleAvatar(
                                backgroundColor: colorScheme.surfaceContainerHighest,
                                child: Icon(
                                  SolarIconsOutline.infoCircle,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No results found',
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try different keywords or browse all FAQs',
                                style: TextStyle(
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...filteredFaqs.map(
                            (faq) => ExpansionTile(
                              backgroundColor:
                                  context.colors.secondaryContainer,
                              collapsedShape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: Text(
                                faq['question']!,
                                style: TextStyle(color: colorScheme.onSurface),
                              ),
                              expandedAlignment: Alignment.centerLeft,
                              expandedCrossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  child: Text(faq['answer']!),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed:
                        () => launchUrl(Uri.parse("https://kuber.app/support")),
                    child: Text("Contact Support"),
                  ).phv(16, 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
