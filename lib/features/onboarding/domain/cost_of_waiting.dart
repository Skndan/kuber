import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

enum CostKind { smallPayments, unknownLastMonth, tight, sms }

class CostCard {
  const CostCard({
    required this.kind,
    this.monthly,
    this.yearly,
    this.tightTime,
  });

  final CostKind kind;
  final Money? monthly;
  final Money? yearly;
  final TightTime? tightTime;
}

/// Up to three cards, in the order listed in the plan.
List<CostCard> costCards(QuizAnswers quiz) {
  final cards = <CostCard>[
    if (quiz.smallPerMonth != null && quiz.smallPerYear != null)
      CostCard(
        kind: CostKind.smallPayments,
        monthly: quiz.smallPerMonth,
        yearly: quiz.smallPerYear,
      ),
    if (quiz.lastMonth == LastMonth.rough || quiz.lastMonth == LastMonth.unknown)
      const CostCard(kind: CostKind.unknownLastMonth),
    if (quiz.tightTime != null && quiz.tightTime != TightTime.never)
      CostCard(kind: CostKind.tight, tightTime: quiz.tightTime),
    if (quiz.tracking == TrackingHabit.bankSms)
      const CostCard(kind: CostKind.sms),
  ];
  return cards.take(3).toList();
}

bool showsPositiveCost(QuizAnswers quiz) =>
    costCards(quiz).isEmpty &&
    quiz.lastMonth == LastMonth.exact &&
    quiz.tightTime == TightTime.never;
