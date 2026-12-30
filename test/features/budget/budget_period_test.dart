import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

void main() {
  final date = DateTime(2026, 12, 30, 19, 30); // Wednesday

  test('daily covers one day', () {
    expect(budgetPeriodRange('daily', date), (
      start: DateTime(2026, 12, 30),
      end: DateTime(2026, 12, 30),
    ));
  });

  test('weekly runs Monday to Sunday', () {
    expect(budgetPeriodRange('weekly', date), (
      start: DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 3),
    ));
  });

  test('monthly covers the calendar month', () {
    expect(budgetPeriodRange('monthly', date), (
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    ));
  });

  test('yearly covers the calendar year', () {
    expect(budgetPeriodRange('yearly', date), (
      start: DateTime(2026, 1, 1),
      end: DateTime(2026, 12, 31),
    ));
  });

  test('unknown periods have no range', () {
    expect(budgetPeriodRange('hourly', date), isNull);
  });

  test('daysLeft counts whole calendar days including today', () {
    expect(daysLeft(DateTime(2026, 12, 27, 22), DateTime(2026, 12, 31)), 5);
    expect(daysLeft(DateTime(2026, 12, 31, 8), DateTime(2026, 12, 31)), 1);
    expect(daysLeft(DateTime(2027), DateTime(2026, 12, 31)), 1);
    expect(nextDay(DateTime(2026, 12, 31, 8)), DateTime(2027));
  });
}
