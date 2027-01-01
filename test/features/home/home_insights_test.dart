import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/categoryBudget.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/product/db/schema/userBudget.schema.dart';

Money rs(int rupees) => Money.rupees(rupees);

Account account(int type, int balance) =>
    Account()
      ..accountType = (AccountType()..id = type)
      ..balance = rs(balance);

Category category(String name, [CategoryType type = CategoryType.debit]) =>
    Category()
      ..name = name
      ..type = type;

final food = category('Food');

Transaction tx(
  int amount, {
  Category? of,
  TransactionKind kind = TransactionKind.expense,
  DateTime? at,
  String? merchant,
  String? mode,
}) =>
    Transaction()
      ..amount = rs(amount)
      ..category = of ?? food
      ..kind = kind
      ..merchant = merchant
      ..paymentMode = mode
      ..createdAt = at ?? DateTime(2026, 6, 10, 12);

void main() {
  test('cards and loans are owed', () {
    final held = moneyHeld([
      account(2, 500),
      account(4, 2000),
      account(3, -300),
      account(7, 9000),
      Account()..balance = rs(50),
    ]);
    expect(held.have, rs(2550));
    expect(held.cards, rs(300));
    expect(held.loans, rs(9000));
  });

  test('an overpaid card adds to the money held', () {
    final held = moneyHeld([account(4, 2000), account(3, 200)]);
    expect(held.have - held.cards, rs(2200));
  });

  test('income, spending and savings do not overlap', () {
    final rows = [
      tx(900),
      tx(100, kind: TransactionKind.refund),
      tx(
        5000,
        of: category('Salary', CategoryType.credit),
        kind: TransactionKind.income,
      ),
      tx(700, of: category('Mutual Funds', CategoryType.investment)),
      tx(300, kind: TransactionKind.transfer)
        ..category = null
        ..account = account(4, 0)
        ..toAccount = account(6, 0),
      tx(200, kind: TransactionKind.transfer)
        ..category = null
        ..account = account(4, 0)
        ..toAccount = account(2, 0),
    ];
    expect(totalSpend(rows), rs(800));
    expect(totalIncome(rows), rs(5000));
    expect(totalSetAside(rows), rs(1000));
  });

  test('the last seven days end today and cross a month', () {
    final days = lastSevenDays([
      tx(40, at: DateTime(2026, 6, 3, 23, 59)),
      tx(70, at: DateTime(2026, 5, 28)),
      tx(99, at: DateTime(2026, 5, 27, 23, 59)),
    ], DateTime(2026, 6, 3, 9));
    expect(days.map((d) => d.day.day), [28, 29, 30, 31, 1, 2, 3]);
    expect(days.first.amount, rs(70));
    expect(days.last.amount, rs(40));
    expect(days[3].amount, Money.zero);
  });

  group('last six months', () {
    Transaction pay(int amount, DateTime at) => tx(
      amount,
      of: category('Salary', CategoryType.credit),
      kind: TransactionKind.income,
      at: at,
    );

    test('runs across the new year and splits income from spending', () {
      final months = lastSixMonths([
        pay(5000, DateTime(2026, 12, 31, 23, 59)),
        tx(900, at: DateTime(2026, 12, 1)),
        tx(40, at: DateTime(2027, 1, 1)),
        tx(70, at: DateTime(2026, 7, 31, 23, 59)),
      ], DateTime(2027, 1, 1, 9));

      expect(months.map((m) => m.start.month), [8, 9, 10, 11, 12, 1]);
      expect(months[4].income, rs(5000));
      expect(months[4].spent, rs(900));
      expect(months.last.income, Money.zero);
      expect(months.last.spent, rs(40));
      expect(months.first.spent, Money.zero);
    });

    test('follows the month start day', () {
      final months = lastSixMonths(
        [
          pay(5000, DateTime(2026, 5, 25)),
          tx(60, at: DateTime(2026, 5, 24, 23, 59)),
        ],
        DateTime(2026, 6, 10),
        monthStartDay: 25,
      );
      expect(months.last.start, DateTime(2026, 5, 25));
      expect(months.last.income, rs(5000));
      expect(months.last.spent, Money.zero);
      expect(months[4].spent, rs(60));
    });
  });

  group('against last month', () {
    final now = DateTime(2026, 6, 10, 18);

    test('compares up to the same day', () {
      expect(
        spendAgainstLastMonth([
          tx(500, at: DateTime(2026, 5, 2)),
          tx(300, at: DateTime(2026, 5, 10, 22)),
          tx(9000, at: DateTime(2026, 5, 11)),
          tx(600, at: DateTime(2026, 6, 4)),
        ], now),
        rs(-200),
      );
    });

    test('says nothing when last month was only partly logged', () {
      expect(
        spendAgainstLastMonth([
          tx(500, at: DateTime(2026, 5, 8)),
          tx(600, at: DateTime(2026, 6, 4)),
        ], now),
        isNull,
      );
    });

    test('stops at the end of a shorter month', () {
      expect(
        spendAgainstLastMonth([
          tx(100, at: DateTime(2026, 2, 1)),
          tx(50, at: DateTime(2026, 2, 28)),
          tx(400, at: DateTime(2026, 3, 1)),
        ], DateTime(2026, 3, 31)),
        rs(250),
      );
    });
  });

  test('limits use the alert level of their budget, closest first', () {
    CategoryWiseBudget limit(String name, int spent) => CategoryWiseBudget(
      category: category(name),
      categoryBudget:
          CategoryBudget()
            ..planned = rs(100)
            ..spent = rs(spent),
    );
    final limits = limitsToWatch([
      BudgetDetails(
        userBudget: UserBudget(),
        budget: Budget()..alert = 80,
        categoryBudget: [limit('A', 79), limit('B', 80), limit('C', 130)],
      ),
    ]);
    expect(limits.map((l) => l.category.name), ['C', 'B']);
  });

  test('merchants merge by name and skip blanks', () {
    final rows = [
      tx(100, merchant: 'Swiggy', mode: 'UPI'),
      tx(50, merchant: 'swiggy ', mode: 'UPI'),
      tx(120, merchant: 'Zepto', mode: 'Cash'),
      tx(900, merchant: '  '),
    ];
    expect(spendByMerchant(rows), [
      (name: 'Swiggy', amount: rs(150)),
      (name: 'Zepto', amount: rs(120)),
    ]);
    expect(spendByPaymentMode(rows).first, (name: 'UPI', amount: rs(150)));
  });
}
