import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

enum OnboardingStep {
  welcome,
  name,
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

const starterAccountLabels = {
  StarterAccount.cash: 'Cash',
  StarterAccount.bank: 'Bank account',
  StarterAccount.wallet: 'UPI wallet',
  StarterAccount.card: 'Credit card',
};

/// One account the user says they have. A type can appear more than once.
class DraftAccount {
  DraftAccount(
    this.type, {
    String? id,
    this.name,
    this.amount = Money.zero,
  }) : id = id ?? type.name;

  /// Unique in the draft. The first of a type uses the type's name, which is
  /// how older drafts stored it.
  final String id;
  final StarterAccount type;

  /// Null until the user names it.
  String? name;

  /// What the user has, or owes on a card, before the first expense.
  /// Zero when left empty.
  Money amount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'name': name,
    'amount': amount.paise,
  };

  static DraftAccount fromJson(Map<dynamic, dynamic> json) => DraftAccount(
    StarterAccount.values.byName(json['type'] as String),
    id: json['id'] as String,
    name: json['name'] as String?,
    amount: Money(json['amount'] as int),
  );
}

/// The chosen name or the type, numbered when an earlier account has the same.
String accountLabel(DraftAccount account, List<DraftAccount> accounts) {
  String base(DraftAccount a) => a.name ?? starterAccountLabels[a.type]!;
  final label = base(account);
  final earlier =
      accounts
          .takeWhile((other) => other.id != account.id)
          .where((other) => base(other) == label)
          .length;
  return earlier == 0 ? label : '$label ${earlier + 1}';
}

/// Money left once card dues are paid. Null until an amount is entered.
Money? availableMoney(List<DraftAccount> accounts) {
  if (accounts.every((account) => account.amount == Money.zero)) return null;
  return accounts.fold<Money>(
    Money.zero,
    (sum, account) =>
        account.type == StarterAccount.card
            ? sum - account.amount
            : sum + account.amount,
  );
}

typedef FirstExpense = ({
  Money amount,
  String category,
  String account, // DraftAccount.id
  DateTime at,
});

class OnboardingDraft {
  OnboardingStep step = OnboardingStep.welcome;
  String? name;
  String? persona;
  Set<String> goals = {};
  Set<String> areas = {};
  QuizAnswers quiz = QuizAnswers();

  List<DraftAccount> accounts = [DraftAccount(StarterAccount.cash)];
  /// The limit for one [budgetPeriod]. Null when skipped.
  Money? budget;

  /// 'daily', 'weekly', 'monthly' or 'yearly'.
  String budgetPeriod = 'monthly';

  String get budgetTitle =>
      '${budgetPeriod[0].toUpperCase()}${budgetPeriod.substring(1)} budget';

  int monthStartDay = 1;
  bool monthStartAnswered = false;
  FirstExpense? firstExpense;
  ({int hour, int minute})? reminder;
  bool quizOnly = false;

  /// Where the first expense was paid from. Falls back to the first account
  /// when the chosen one was removed later.
  DraftAccount? get expenseAccount =>
      accounts.where((a) => a.id == firstExpense?.account).firstOrNull ??
      accounts.firstOrNull;

  DraftAccount addAccount(StarterAccount type) {
    final ids = {for (final account in accounts) account.id};
    var id = type.name;
    for (var n = 2; ids.contains(id); n++) {
      id = '${type.name}$n';
    }
    final account = DraftAccount(type, id: id);
    accounts.add(account);
    return account;
  }

  Map<String, dynamic> toJson() => {
    'step': step.name,
    'name': name,
    'persona': persona,
    'goals': goals.toList(),
    'areas': areas.toList(),
    'quiz': quiz.toJson(),
    'accounts': [for (final account in accounts) account.toJson()],
    'monthlyBudget': budget?.paise,
    'budgetPeriod': budgetPeriod,
    'monthStartDay': monthStartDay,
    'monthStartAnswered': monthStartAnswered,
    'firstExpense':
        firstExpense == null
            ? null
            : {
              'amount': firstExpense!.amount.paise,
              'category': firstExpense!.category,
              'account': firstExpense!.account,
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
    draft.name = json['name'] as String?;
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
    if (accounts is List) {
      draft.accounts = [
        for (final account in accounts) DraftAccount.fromJson(account as Map),
      ];
    } else if (accounts is Map) {
      // Older drafts kept one balance per type.
      draft.accounts = [
        for (final entry in accounts.entries)
          DraftAccount(
            StarterAccount.values.byName(entry.key as String),
            amount: Money(entry.value as int),
          ),
      ];
    }
    draft.budget =
        json['monthlyBudget'] is int ? Money(json['monthlyBudget'] as int) : null;
    draft.budgetPeriod = json['budgetPeriod'] as String? ?? 'monthly';
    draft.monthStartDay = json['monthStartDay'] as int? ?? 1;
    draft.monthStartAnswered = json['monthStartAnswered'] == true;
    final expense = json['firstExpense'];
    if (expense is Map) {
      draft.firstExpense = (
        amount: Money(expense['amount'] as int),
        category: expense['category'] as String,
        account: expense['account'] as String,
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
