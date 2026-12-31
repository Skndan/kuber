import 'package:kuber/features/onboarding/domain/question_model.dart';

final List<OnboardingQuestion> onboardingQuestions = [
  OnboardingQuestion(
    index: 0,
    question: "What best describes you?",
    options: [
      OnboardingOption("Student", "🎓"),
      OnboardingOption("Salaried", "💼"),
      OnboardingOption("Freelancer", "✍️"),
      OnboardingOption("Business Owner", "🏢"),
      OnboardingOption("Homemaker", "🏠"),
      OnboardingOption("Retired", "🎂"),
    ],
  ),
  OnboardingQuestion(
    index: 1,
    question: "What are your main financial goals?",
    options: [
      OnboardingOption("Track spending", "📊"),
      OnboardingOption("Save goals", "🐷"),
      OnboardingOption("Monthly budgeting", "📅"),
      OnboardingOption("Cut expenses", "✂️"),
      OnboardingOption("Family track", "👨‍👩‍👧‍👦"),
    ],
    isMultiSelect: true,
  ),
  OnboardingQuestion(
    index: 2,
    question: "What categories do you usually care about?",
    options: [
      OnboardingOption("Food & Dining", "🍽️"),
      OnboardingOption("Groceries", "🛒"),
      OnboardingOption("Vegetables", "🥕"),

      OnboardingOption("Savings & MFs", "📈"),
      OnboardingOption("EMI & Loans", "🧾️"),
      OnboardingOption("Insurance", "📉"),

      OnboardingOption("Travel", "🚗️"),
      OnboardingOption("Bills & Utilities", "💡️"),
      OnboardingOption("Personal Care", "💅"),

      OnboardingOption("Entertainment", "🎬"),
      OnboardingOption("Healthcare", "🏥"),
      OnboardingOption("Learning", "🎓"),

      OnboardingOption("Pets", "🐶"),
      OnboardingOption("Sports", "🏀"),
      OnboardingOption("Others", "🧩"),
    ],
    isMultiSelect: true,
  ),
];
