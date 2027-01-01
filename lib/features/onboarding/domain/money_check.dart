import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

/// In display order. The plan fixes the first weak one first.
enum MoneyArea { knowing, planning, early, oneView, consistency }

List<MoneyArea> weakAreas(QuizAnswers q) => [
  if (q.lastMonth case LastMonth.rough || LastMonth.unknown) MoneyArea.knowing,
  if (q.budgeting case Budgeting.none || Budgeting.rough) MoneyArea.planning,
  if (q.overspend != null && q.overspend != Overspend.rightAway)
    MoneyArea.early,
  if (q.places case Places.two || Places.three || Places.few || Places.many)
    MoneyArea.oneView,
  if (q.triedBefore != null && q.triedBefore != TriedBefore.still)
    MoneyArea.consistency,
];
