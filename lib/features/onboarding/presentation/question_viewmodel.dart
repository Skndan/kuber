import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/onboarding/domain/complete_onboarding_use_case.dart';
import 'package:kuber/features/onboarding/domain/onboarding_questions.dart';
import 'package:kuber/features/onboarding/domain/question_model.dart';

class QuestionViewModel extends BaseModel {
  QuestionViewModel({required CompleteOnboardingUseCase completeOnboarding}) {
    submit = bindCommand(
      Command0(() => guard(() => completeOnboarding(selectedAnswers))),
    );
  }

  late final Command0<OnboardingResult> submit;

  final List<OnboardingQuestion> questions = onboardingQuestions;
  final Map<int, List<String>> selectedAnswers = {};
  int currentStep = 0;

  void toggleOption(int stepIndex, String option) {
    final question = questions[stepIndex];
    final selected = selectedAnswers[stepIndex] ?? [];

    if (question.isMultiSelect) {
      if (selected.contains(option)) {
        selected.remove(option);
      } else {
        selected.add(option);
      }
      selectedAnswers[stepIndex] = selected;
    } else {
      selectedAnswers[stepIndex] = [option];
    }

    notifyListeners();
  }
}
