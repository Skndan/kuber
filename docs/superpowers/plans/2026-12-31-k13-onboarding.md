# Onboarding Journey (K-13) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A new user learns where they fall short and what not tracking costs them, gets a plan built from their answers, and reaches home with categories, an account, a budget and one real expense already there.

**Architecture:** One route driven by a saved draft. Twenty required quiz questions, a money check, a cost screen, and a personal plan, then setup. Completion writes everything in one database transaction. Home shows the plan, a setup checklist, and real spending.

**Tech Stack:** Flutter, Drift, provider, go_router, `flutter_animate`. No new packages. Depends on K-35 transaction kinds.

## Global Constraints

- Works in airplane mode: no network images, Lottie files or web views in this flow.
- Animate only transforms, opacity and custom painting. Dispose every controller.
- When the system asks for reduced motion, show final states with no loops.
- Support light and dark themes, 200% text and a 360 dp wide screen. Touch targets are at least 48 dp.
- Domain code must not import Flutter or Drift.
- Do not mention bank or UPI capture until K-19 ships. The SMS card describes what banks are changing and must not suggest Kuber reads messages.
- Quiz, money check, cost and plan have Back but no Skip. Setup steps keep Skip.
- Do not commit unless the user asks.

---

### Task 5: Draft and completion

**Files:**
- Create: `lib/features/onboarding/domain/onboarding_draft.dart`, `onboarding_draft_repository.dart`, `lib/features/onboarding/data/prefs_onboarding_draft_repository.dart`
- Modify: `complete_onboarding_use_case.dart`, `dashboard_config.dart`, `starter_categories.dart`, `onboarding_questions.dart`, `pref.dart`, `app_providers.dart`
- Test: `test/features/onboarding/onboarding_test.dart`

**Interfaces:**
- Produces: `OnboardingStep`, `StarterAccount`, `OnboardingDraft`, `OnboardingDraftRepository`
- Produces: `CompleteOnboardingUseCase.call(OnboardingDraft)`
- Consumes: `TransactionDraft` with kind from K-35

- [ ] **Step 1: Write failing tests**

A draft survives a JSON round trip, and unreadable JSON gives a fresh draft. A full draft creates the categories, accounts, budget and expense, and marks the session logged in. An empty draft creates the default categories and a zero Cash account, but no budget and no expense. Entering ₹10,000 in cash and a ₹240 expense ends with a balance of ₹10,000. A card with ₹5,000 due is stored as -₹5,000. A failure halfway leaves no rows and does not log the user in.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/onboarding/onboarding_test.dart`

- [ ] **Step 3: Implement completion**

```dart
enum OnboardingStep {
  welcome,
  persona, goals, savingFor, savingTarget,
  tracking, lastMonth, triedBefore, obstacle,
  payment, places, smallCount, smallAmount, budgeting, overspend, tightTime,
  categories, focus, income, monthStart, dailyTime,
  moneyCheck, cost, plan,
  accounts, budget, firstExpense, reminder, ready,
}
enum StarterAccount { cash, bank, wallet, card }

typedef FirstExpense = ({
  Money amount, String category, StarterAccount account, DateTime at,
});
```

Completion follows the plan snippet: configure dashboard from persona and goals, save starter categories, create accounts (card balances stored negative), add the first expense amount back onto the chosen account because the user typed what they have now, save the budget if set, create the expense, mark logged in. `configureDashboard` accepts missing answers. `starterCategoriesFor` removes duplicate names and uses the default areas when none are picked. Persona fallback budgets: Student ₹8,000, Salaried ₹30,000, Freelancer ₹25,000, Business Owner ₹50,000, Homemaker ₹25,000, Retired ₹20,000, otherwise ₹20,000.

- [ ] **Step 4: Run the onboarding tests**

---

### Task 5B: Quiz answers, cost and personal plan

**Files:**
- Create: `quiz_answers.dart`, `money_check.dart`, `money_plan.dart`, `cost_of_waiting.dart`, `money_plan_repository.dart`, `prefs_money_plan_repository.dart`
- Modify: `onboarding_questions.dart`, `question_model.dart`, `pref.dart`, `complete_onboarding_use_case.dart`, `delete_local_data_use_case.dart`
- Test: `test/features/onboarding/money_plan_test.dart`

- [ ] **Step 1: Write the failing tests**

```dart
test('small payments use the low end of the answer', () {
  final quiz = QuizAnswers()
    ..smallPerDay = 3
    ..smallAmount = rs(100);
  expect(quiz.smallPerMonth, rs(9000));
  expect(quiz.smallPerYear, rs(109500));
});

test('the plan cuts one in five small payments', () {
  final quiz = QuizAnswers()
    ..smallPerDay = 3
    ..smallAmount = rs(100)
    ..incomeFrom = rs(30000);
  final plan = buildMoneyPlan(quiz, persona: 'Salaried');
  expect(plan.smallPerDayLimit, rs(240));
  expect(plan.freedPerMonth, rs(1800));
  expect(plan.monthlyBudget, rs(24000));
});

test('missing answers produce no findings, cost cards or savings claim', () {
  expect(weakAreas(QuizAnswers()), isEmpty);
  expect(costCards(QuizAnswers()), isEmpty);
  expect(buildMoneyPlan(QuizAnswers()).freedPerMonth, isNull);
});

test('the money check finds only what the answers show', () {
  final quiz = QuizAnswers()
    ..lastMonth = LastMonth.exact
    ..budgeting = Budgeting.none
    ..overspend = Overspend.rightAway
    ..places = Places.one
    ..triedBefore = TriedBefore.quitInWeek;
  expect(weakAreas(quiz), [MoneyArea.planning, MoneyArea.consistency]);
});
```

Also test: at most three cards, in the listed order; someone who tracks exactly and is never short gets the positive version; the SMS card appears only for people who rely on SMS; a plan survives saving and loading; "Delete my data" removes the plan and the draft.

- [ ] **Step 2: Implement `QuizAnswers`, `weakAreas`, `buildMoneyPlan`, `costCards`**

Use the types and functions from the Cursor plan. Income ranges: under ₹15,000 uses ₹10,000; other ranges use their low end. Suggest 80% of income. Do not turn the focus area into a budget category. Save the plan when onboarding completes. Drop income with the draft.

- [ ] **Step 3: Run `flutter test test/features/onboarding/money_plan_test.dart`**

---

### Task 6: Reminder permission

**Files:** `consent.service.dart`, `schedule_reminder_use_case.dart`, `notification_reminder_scheduler.dart`, `profile_test.dart`

- [ ] **Step 1: Write failing tests**

Granted permission schedules the chosen time and enables reminders. Denied permission schedules nothing and leaves them off.

- [ ] **Step 2: Implement**

`IConsentService.requestNotificationPermission()` returns `Future<bool>`. Add `Future<bool> requestPermission()` to `ReminderScheduler`. `scheduleDaily` stops when it returns false. Ask at the reminder step. Schedule after completion succeeds. A scheduling error must not block home.

---

### Task 7: Motion widgets

**Files:** create in `lib/product/components/motion/`, with `test/product/motion_test.dart`

- [ ] **Step 1: Write failing tests**

Each widget settles immediately with reduced motion, and leaves no running ticker after disposal.

- [ ] **Step 2: Implement widgets**

```dart
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  // Scale to 0.96 in 90 ms and spring back. Light haptic on selection.
}

class StepTransition extends StatelessWidget {
  const StepTransition({
    super.key,
    required this.forward,
    required this.child,
  });
  final bool forward;
  final Widget child;
  // 350 ms shared-axis slide and fade. Back reverses it.
}

class CoinFall extends StatefulWidget {
  const CoinFall({super.key, required this.scene});
  final CoinScene scene; // slip, drain, catch
  // One painter, one controller, 24 coins.
}

class CountUpAmount extends StatelessWidget {
  const CountUpAmount({super.key, required this.monthly, required this.yearly});
  final Money monthly;
  final Money yearly;
  // Uses AnimatedFlipCounter.
}

class PlanAssembly extends StatefulWidget {
  const PlanAssembly({super.key, required this.lines, required this.child});
  final List<String> lines;
  final Widget child;
  // Lines tick in and stack into the plan card. Tapping finishes it.
}

class CoinBurst extends StatefulWidget {
  const CoinBurst({super.key});
  // 60 particles for 1.2 seconds, played once.
}

class JourneyProgress extends StatelessWidget {
  const JourneyProgress({super.key, required this.chapter, required this.progress});
  final int chapter; // 0 You, 1 Tracking, 2 Slips, 3 Plan, 4 Setup
  final double progress;
}

class MoneyCheckReveal extends StatefulWidget {
  const MoneyCheckReveal({super.key, required this.areas});
  final List<({String title, bool weak})> areas;
}
```

Staggered option entrances use `flutter_animate`, 40 ms apart.

- [ ] **Step 3: Run `flutter test test/product/motion_test.dart`**

---

### Task 8: The onboarding flow

**Files:**
- Create: `onboarding_flow_view.dart`, `onboarding_flow_viewmodel.dart`, `widgets/home_preview_card.dart`, `steps/question_step.dart`, welcome, money check, cost, plan, and five setup step files
- Modify: `routes.dart`, `app_router.dart`, `splash_view.dart`, `app_harness.dart`
- Delete: old onboarding screens, `/question` routes, slider images, `confetti.html`

**View model:**

```dart
class OnboardingFlowViewModel extends BaseModel {
  OnboardingDraft get draft;
  List<Category> get expenseCategories;
  Money? get previewRemaining;
  void edit(void Function(OnboardingDraft draft) change);
  bool get canContinue;
  bool get canSkip;
  Future<void> next();
  Future<void> skip();
  Future<void> back();
  List<MoneyArea> get weak;
  List<CostCard> get costs;
  MoneyPlan get plan;
  late final Command1<void, ({int hour, int minute})> enableReminder;
  late final Command0<void> finish;
}
```

- [ ] **Step 1: Write failing view model tests**

Next, back and skip; an unanswered question can't be passed and offers no Skip; "Prefer not to say" counts as an answer; "None" passes over the amount question; one picked area fills in the focus; the payment answer preselects accounts; no cost cards shows the positive version; changing an answer updates the money check and plan; resume from a saved step; a failed finish keeps the draft and can be retried; tapping Finish twice creates one set of data.

- [ ] **Step 2: Rewrite `test/app/first_expense_test.dart`**

Go through all steps with reduced motion. Assert home shows the budget, the expense and the account. Add a second journey that answers the quiz and skips every setup step.

- [ ] **Step 3: Build the shell and steps**

Copy from the Cursor plan, verbatim.

```dart
class QuestionStep extends StatelessWidget {
  const QuestionStep({
    super.key,
    required this.question,
    required this.options,
    required this.selected,
    required this.multi,
    required this.onSelect,
  });
  final String question;
  final List<(String label, String emoji)> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onSelect;
}

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key, required this.onStart});
  final VoidCallback onStart;
  // "Where did last month's money go?" Button: "Build my plan". CoinFall slip.
}

class MoneyCheckStep extends StatelessWidget {
  const MoneyCheckStep({super.key, required this.weak, required this.tracking});
  final List<MoneyArea> weak;
  final TrackingHabit? tracking;
}

class CostStep extends StatelessWidget {
  const CostStep({super.key, required this.cards, required this.positive});
  final List<CostCard> cards;
  final bool positive;
}

class PlanStep extends StatelessWidget {
  const PlanStep({super.key, required this.plan, required this.onStart});
  final MoneyPlan plan;
  final VoidCallback onStart;
}

class AccountsStep extends StatelessWidget { /* Cash, Bank, Wallet, Card */ }
class BudgetStep extends StatelessWidget { /* suggested amount, slider, month start */ }
class FirstExpenseStep extends StatelessWidget { /* amount, category, account */ }
class ReminderStep extends StatelessWidget { /* 1 PM, 7 PM, 9 PM, custom */ }
class ReadyStep extends StatelessWidget { /* Day 1 of your plan is done */ }

class HomePreviewCard extends StatelessWidget {
  const HomePreviewCard({super.key, this.remaining, this.spentToday});
  final Money? remaining;
  final Money? spentToday;
  // Reuses AnimatedFlipCounter and home card colours. Untouched values as outlines.
}
```

Replace the splash's network Lottie with a local animation. System back goes to the previous step.

- [ ] **Step 4: Run `flutter test`**

---

### Task 9: Setup checklist and real spending

**Files:**
- Create: `setup_checklist.dart`, `spend_breakdown.dart`, `plan_card.dart`, `missed_days_note.dart`
- Modify: `home_view.dart`, `home_viewmodel.dart`, `card_widget.dart`, `budget_spending.dart`
- Delete: `account_callout.dart`, `budget_callout.dart`, four chart PNGs

- [ ] **Step 1: Write failing tests**

Checklist shows only what is missing and disappears when complete or dismissed. Breakdown uses real transactions, subtracts refunds and ignores transfers. Opening home without a budget shows no error toast. Missed-days note appears after 2 days and not after "I spent nothing". Building a plan from home leaves accounts, categories and budgets unchanged.

- [ ] **Step 2: Implement `spendByCategory` and home widgets**

```dart
List<({Category category, Money amount})> spendByCategory(
  Iterable<Transaction> rows,
) {
  final totals = <String, ({Category category, Money amount})>{};
  for (final tx in rows.where(isSpend)) {
    final category = tx.category!;
    final before = totals[category.id]?.amount ?? Money.zero;
    totals[category.id] = (
      category: category,
      amount: before + spendAmount(tx),
    );
  }
  return totals.values.where((t) => t.amount > Money.zero).toList()
    ..sort((a, b) => b.amount.paise.compareTo(a.amount.paise));
}

class SetupChecklist extends StatelessWidget { /* five items */ }
class PlanCard extends StatelessWidget { /* goal, focus, logged this month */ }
class MissedDaysNote extends StatelessWidget { /* after 2 days */ }
class SpendBreakdown extends StatelessWidget { /* StackedBar or outline */ }
```

Without a budget, the main card becomes "Set a monthly budget". Existing installs with no plan get "Build my plan" on the checklist.

- [ ] **Step 3: Run `flutter test`**

---

### Task 10: Verify and document

- [ ] Run `flutter analyze --no-fatal-infos --no-fatal-warnings`, `flutter test --coverage`, and `python3 .github/scripts/check_money_coverage.py coverage/lcov.info`.
- [ ] Device checks: airplane mode, resume, deny notifications, large text, dark theme, upgrade.
- [ ] Tick K-13 and K-35. Mark K-11's chart work as partly done. Record K-14 events without amounts or names.
- [ ] Run `trail build`.
