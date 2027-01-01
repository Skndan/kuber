import 'package:kuber/features/onboarding/domain/money_check.dart';

String moneyAreaLabel(MoneyArea? area) => switch (area) {
  MoneyArea.knowing => 'Knowing where it went',
  MoneyArea.planning => 'Planning the month',
  MoneyArea.early => 'Catching overspend early',
  MoneyArea.oneView => 'One view of every account',
  MoneyArea.consistency => 'Sticking with it',
  null => 'Keep the habits that already work',
};

String moneyAreaAction(MoneyArea area) => switch (area) {
  MoneyArea.knowing => 'Log each expense and Kuber keeps the total.',
  MoneyArea.planning => "Set one monthly number and see what's left.",
  MoneyArea.early => "Check what's left before you spend.",
  MoneyArea.oneView => 'Keep every account and cash in one list.',
  MoneyArea.consistency =>
    'One small log a day, with a reminder if you want it.',
};
