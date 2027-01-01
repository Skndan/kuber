import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

String savingForLabel(SavingFor? goal) => switch (goal) {
  SavingFor.emergency => 'your emergency fund',
  SavingFor.trip => 'your trip',
  SavingFor.debt => 'clearing a debt',
  SavingFor.purchase => 'something you want',
  SavingFor.family => 'your family',
  null => 'your goal',
};

String savingForEmoji(SavingFor? goal) => switch (goal) {
  SavingFor.emergency => '🛟',
  SavingFor.trip => '✈️',
  SavingFor.debt => '💳',
  SavingFor.purchase => '🛍️',
  SavingFor.family => '👨‍👩‍👧',
  null => '🎯',
};
