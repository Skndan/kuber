import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

enum OnboardingStep {
  welcome,
  persona,
  goals,
  savingFor,
  savingTarget,
  tracking,
  lastMonth,
  triedBefore,
  obstacle,
  payment,
  places,
  smallCount,
  smallAmount,
  budgeting,
  overspend,
  tightTime,
  categories,
  focus,
  income,
  monthStart,
  dailyTime,
  moneyCheck,
  cost,
  plan,
  accounts,
  budget,
  firstExpense,
  reminder,
  ready,
}

enum StarterAccount { cash, bank, wallet, card }

typedef FirstExpense = ({
  Money amount,
  String category,
  StarterAccount account,
  DateTime at,
});

class OnboardingDraft {
  OnboardingStep step = OnboardingStep.welcome;
  String? persona;
  Set<String> goals = {};
  Set<String> areas = {};
  QuizAnswers quiz = QuizAnswers();

  /// What the user has now, or owes on a card. Zero when left empty.
  Map<StarterAccount, Money> accounts = {StarterAccount.cash: Money.zero};
  Money? monthlyBudget;
  int monthStartDay = 1;
  bool monthStartAnswered = false;
  FirstExpense? firstExpense;
  ({int hour, int minute})? reminder;
  bool quizOnly = false;

  Map<String, dynamic> toJson() => {
    'step': step.name,
    'persona': persona,
    'goals': goals.toList(),
    'areas': areas.toList(),
    'quiz': quiz.toJson(),
    'accounts': {
      for (final entry in accounts.entries) entry.key.name: entry.value.paise,
    },
    'monthlyBudget': monthlyBudget?.paise,
    'monthStartDay': monthStartDay,
    'monthStartAnswered': monthStartAnswered,
    'firstExpense':
        firstExpense == null
            ? null
            : {
              'amount': firstExpense!.amount.paise,
              'category': firstExpense!.category,
              'account': firstExpense!.account.name,
              'at': firstExpense!.at.toIso8601String(),
            },
    'reminder':
        reminder == null
            ? null
            : {'hour': reminder!.hour, 'minute': reminder!.minute},
    'quizOnly': quizOnly,
  };

  static OnboardingDraft fromJson(Map<String, dynamic> json) {
    final draft = OnboardingDraft();
    draft.step = OnboardingStep.values.firstWhere(
      (s) => s.name == json['step'],
      orElse: () => OnboardingStep.welcome,
    );
    draft.persona = json['persona'] as String?;
    draft.goals = {...?(json['goals'] as List?)?.cast<String>()};
    draft.areas = {...?(json['areas'] as List?)?.cast<String>()};
    draft.quiz = QuizAnswers.fromJson(
      json['quiz'] is Map<String, dynamic>
          ? json['quiz'] as Map<String, dynamic>
          : json['quiz'] is Map
          ? Map<String, dynamic>.from(json['quiz'] as Map)
          : null,
    );
    final accounts = json['accounts'];
    if (accounts is Map) {
      draft.accounts = {
        for (final entry in accounts.entries)
          StarterAccount.values.firstWhere((a) => a.name == entry.key): Money(
            entry.value as int,
          ),
      };
    }
    draft.monthlyBudget =
        json['monthlyBudget'] is int ? Money(json['monthlyBudget'] as int) : null;
    draft.monthStartDay = json['monthStartDay'] as int? ?? 1;
    draft.monthStartAnswered = json['monthStartAnswered'] == true;
    final expense = json['firstExpense'];
    if (expense is Map) {
      draft.firstExpense = (
        amount: Money(expense['amount'] as int),
        category: expense['category'] as String,
        account: StarterAccount.values.firstWhere(
          (a) => a.name == expense['account'],
        ),
        at: DateTime.parse(expense['at'] as String),
      );
    }
    final reminder = json['reminder'];
    if (reminder is Map) {
      draft.reminder = (
        hour: reminder['hour'] as int,
        minute: reminder['minute'] as int,
      );
    }
    draft.quizOnly = json['quizOnly'] == true;
    return draft;
  }
}
