import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';
import 'package:kuber/features/budget/domain/budget_spending.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

typedef DaySpend = ({DateTime day, Money amount});
typedef MonthFlow = ({DateTime start, Money income, Money spent});
typedef PaidTotal = ({String name, Money amount});
typedef LimitStatus = ({Category category, Money spent, Money planned});

// Ids from the account type picker.
const _creditCard = 3;
const _investment = 6;
const _loan = 7;
const _mortgage = 8;

bool inPeriod(Transaction tx, BudgetPeriod period) =>
    !tx.createdAt.isBefore(startOfDay(period.start)) &&
    tx.createdAt.isBefore(nextDay(period.end));

/// Adds up accounts. A card keeps its sign, because it can be overpaid.
/// A loan counts as owed with either sign, since people enter what they owe
/// both ways.
({Money have, Money cards, Money loans}) moneyHeld(Iterable<Account> accounts) {
  var have = Money.zero;
  var cards = Money.zero;
  var loans = Money.zero;
  for (final account in accounts) {
    final balance = account.balance;
    switch (account.accountType?.id) {
      case _creditCard:
        // Signed, because a card can be overpaid.
        cards -= balance;
      case _loan || _mortgage:
        loans += balance < Money.zero ? -balance : balance;
      default:
        have += balance;
    }
  }
  return (have: have, cards: cards, loans: loans);
}

Money totalSpend(Iterable<Transaction> rows) =>
    rows.where(isSpend).fold(Money.zero, (sum, tx) => sum + spendAmount(tx));

Money totalIncome(Iterable<Transaction> rows) => rows
    .where((tx) => tx.kind == TransactionKind.income)
    .fold(Money.zero, (sum, tx) => sum + tx.amount);

/// Saving and investment entries, plus transfers into an investment account.
Money totalSetAside(Iterable<Transaction> rows) => rows
    .where(
      (tx) => switch (tx.kind) {
        TransactionKind.transfer =>
          tx.toAccount?.accountType?.id == _investment &&
              tx.account?.accountType?.id != _investment,
        TransactionKind.expense =>
          tx.category?.type == CategoryType.savings ||
              tx.category?.type == CategoryType.investment,
        _ => false,
      },
    )
    .fold(Money.zero, (sum, tx) => sum + tx.amount);

/// Spending on each of the last seven days, oldest first, ending today.
List<DaySpend> lastSevenDays(Iterable<Transaction> rows, DateTime now) => [
  for (var back = 6; back >= 0; back--)
    () {
      final day = DateTime(now.year, now.month, now.day - back);
      return (
        day: day,
        amount: totalSpend(
          rows.where((tx) => inPeriod(tx, (start: day, end: day))),
        ),
      );
    }(),
];

/// Income and spending in each of the last six month cycles, oldest first,
/// ending with the current one.
List<MonthFlow> lastSixMonths(
  Iterable<Transaction> rows,
  DateTime now, {
  int monthStartDay = 1,
}) {
  final current =
      budgetPeriodRange('monthly', now, monthStartDay: monthStartDay)!.start;
  return [
    for (var back = 5; back >= 0; back--)
      () {
        final start = DateTime(
          current.year,
          current.month - back,
          current.day,
        );
        final month =
            rows
                .where(
                  (tx) => inPeriod(tx, (
                    start: start,
                    end: DateTime(start.year, start.month + 1, start.day - 1),
                  )),
                )
                .toList();
        return (
          start: start,
          income: totalIncome(month),
          spent: totalSpend(month),
        );
      }(),
  ];
}

/// How much more was spent this month than by the same day last month.
///
/// Null unless last month was logged from its first days, because a partial
/// month would make this one look worse than it is.
Money? spendAgainstLastMonth(
  Iterable<Transaction> rows,
  DateTime now, {
  int monthStartDay = 1,
}) {
  final current = budgetPeriodRange(
    'monthly',
    now,
    monthStartDay: monthStartDay,
  );
  if (current == null) return null;
  final start = current.start;
  final previous = budgetPeriodRange(
    'monthly',
    DateTime(start.year, start.month, start.day - 1),
    monthStartDay: monthStartDay,
  );
  if (previous == null) return null;

  final from = previous.start;
  final loggedSoonEnough = rows.any(
    (tx) =>
        tx.createdAt.isBefore(DateTime(from.year, from.month, from.day + 3)),
  );
  if (!loggedSoonEnough) return null;

  final days = daysLeft(start, now);
  final sameDay = DateTime(from.year, from.month, from.day + days - 1);
  final before = totalSpend(
    rows.where(
      (tx) => inPeriod(tx, (
        start: from,
        end: sameDay.isAfter(previous.end) ? previous.end : sameDay,
      )),
    ),
  );
  if (!(before > Money.zero)) return null;
  return totalSpend(rows.where((tx) => inPeriod(tx, current))) - before;
}

/// Category limits at or past their budget's alert level, closest first.
List<LimitStatus> limitsToWatch(Iterable<BudgetDetails> budgets) {
  final found = <String, LimitStatus>{};
  for (final details in budgets) {
    final alert = (details.budget?.alert ?? 50) / 100;
    for (final item in details.categoryBudget ?? const <CategoryWiseBudget>[]) {
      final limit = item.categoryBudget;
      if (!(limit.planned > Money.zero) || !(limit.spent > Money.zero)) {
        continue;
      }
      final ratio = limit.spent.ratioOf(limit.planned);
      if (ratio < alert) continue;
      final known = found[item.category.id];
      if (known != null && known.spent.ratioOf(known.planned) >= ratio) {
        continue;
      }
      found[item.category.id] = (
        category: item.category,
        spent: limit.spent,
        planned: limit.planned,
      );
    }
  }
  return found.values.toList()..sort(
    (a, b) => b.spent.ratioOf(b.planned).compareTo(a.spent.ratioOf(a.planned)),
  );
}

List<PaidTotal> spendByMerchant(Iterable<Transaction> rows) =>
    _spendBy(rows, (tx) => tx.merchant);

List<PaidTotal> spendByPaymentMode(Iterable<Transaction> rows) =>
    _spendBy(rows, (tx) => tx.paymentMode);

/// Totals per name, largest first. Case is ignored and blanks are left out.
List<PaidTotal> _spendBy(
  Iterable<Transaction> rows,
  String? Function(Transaction tx) nameOf,
) {
  final totals = <String, PaidTotal>{};
  for (final tx in rows.where(isSpend)) {
    final name = nameOf(tx)?.trim() ?? '';
    if (name.isEmpty) continue;
    final known = totals[name.toLowerCase()];
    totals[name.toLowerCase()] = (
      name: known?.name ?? name,
      amount: (known?.amount ?? Money.zero) + spendAmount(tx),
    );
  }
  return totals.values.where((t) => t.amount > Money.zero).toList()
    ..sort((a, b) => b.amount.paise.compareTo(a.amount.paise));
}
