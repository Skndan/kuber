import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/style/button.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';

/// Created by Balaji Malathi on 4/19/2025 at 17:15.
class QuestionView extends StatefulWidget {
  const QuestionView({super.key});

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  @override
  Widget build(BuildContext context) {
    return BaseView<QuestionViewModel>(
      onModelReady: (QuestionViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder: (context, model, child) {
        final question = model.questions[model.currentStep];
        final selected = model.selectedAnswers[model.currentStep] ?? [];
        return Scaffold(
          appBar: AppBar(title: Text('Personalize Your Experience')),
          body: Column(
            children: [
              LinearProgressIndicator(
                value: (model.currentStep + 1) / model.questions.length,
                backgroundColor: Colors.grey.shade300,
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              SizedBox(height: 24),
              // Question
              Text(
                question.question,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ).phv(16, 0).pb(8),
              Text(
                question.isMultiSelect
                    ? "(🧠 You can select multiple options)"
                    : "(🎯 Select the one that best describes you)",
              ).pb(36),
              // Options
              Expanded(
                child: GridView.count(
                  crossAxisCount: question.index == 3 ? 3 : 2,
                  childAspectRatio: question.index == 3 ? 0.8 : 1.4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  children:
                      question.options.map((option) {
                        final isSelected = selected.contains(option.label);
                        return GestureDetector(
                          onTap:
                              () => model.toggleOption(
                                model.currentStep,
                                option.label,
                              ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color:
                                    isSelected
                                        ? Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer
                                        : Theme.of(
                                          context,
                                        ).colorScheme.surfaceDim,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color:
                                  isSelected
                                      ? Theme.of(
                                        context,
                                      ).colorScheme.secondaryContainer
                                      : Theme.of(context).colorScheme.surface,
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  option.icon,
                                  style: TextStyle(fontSize: 32),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  option.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),

              // Navigation buttons
              Row(
                children: [
                  if (model.currentStep > 0)
                    ElevatedButton(
                      style: ButtonStyle(
                        elevation: WidgetStateProperty.all(0),
                        minimumSize: WidgetStateProperty.all(Size(64, 40)),
                      ),
                      onPressed: () => setState(() => model.currentStep--),
                      child: const Text("Previous"),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    style: ShadcnStyle.pillButton(context),
                    onPressed:
                        selected.isEmpty
                            ? null
                            : () {
                              if (model.currentStep ==
                                  model.questions.length - 1) {
                                // Final step complete
                                print(
                                  "User responses: ${model.selectedAnswers}",
                                );
                                // Navigate to dashboard or next screen
                                final config = model.configureDashboard(
                                  model.selectedAnswers,
                                );

                                print("Persona: ${config.persona}");
                                print("Widgets: ${config.dashboardWidgets}");
                                print("Bottom Navs: ${config.bottomNavMenus}");
                                print("category: ${config.category}");

                                // Todo: Save and navigate
                                model.submit(config);

                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (context) => HomeView(),
                                //   ),
                                // );
                              } else {
                                setState(() => model.currentStep++);
                              }
                            },
                    child: Text(
                      model.currentStep == model.questions.length - 1
                          ? "Continue"
                          : "Next",
                    ),
                  ),
                ],
              ).phv(16, 16),
            ],
          ),
        );
      },
    );
  }
}
