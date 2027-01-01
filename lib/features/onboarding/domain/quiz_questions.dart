import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/domain/quiz_answers.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.step,
    required this.prompt,
    required this.options,
    this.multi = false,
    this.chapterEnd,
  });

  final OnboardingStep step;
  final String prompt;
  final List<(String label, String emoji)> options;
  final bool multi;
  final String? chapterEnd;
}

const quizQuestions = [
  QuizQuestion(
    step: OnboardingStep.persona,
    prompt: 'What best describes you?',
    options: [
      ('Student', '🎓'),
      ('Salaried', '💼'),
      ('Freelancer', '✍️'),
      ('Business Owner', '🏢'),
      ('Homemaker', '🏠'),
      ('Retired', '🎂'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.goals,
    prompt: 'What do you want from Kuber?',
    multi: true,
    options: [
      ('Track spending', '📊'),
      ('Save goals', '🐷'),
      ('Monthly budgeting', '📅'),
      ('Cut expenses', '✂️'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.savingFor,
    prompt: 'What would you do with extra money?',
    options: [
      ('Emergency fund', '🛟'),
      ('Trip', '✈️'),
      ('Clear a debt', '📉'),
      ('Something I want', '🎁'),
      ('Family', '👪'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.savingTarget,
    prompt: 'How much would you like to keep each month?',
    chapterEnd: 'A clear target makes the rest of the plan easier.',
    options: [
      ('₹500', '💵'),
      ('₹1,000', '💵'),
      ('₹2,000', '💵'),
      ('₹5,000 or more', '💵'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.tracking,
    prompt: 'How do you keep track today?',
    options: [
      ("I don't", '🙈'),
      ('In my head', '🧠'),
      ('Bank SMS', '📩'),
      ('Notes or a sheet', '📝'),
      ('Another app', '📱'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.lastMonth,
    prompt: 'Do you know what you spent last month?',
    options: [('Exactly', '🎯'), ('Roughly', '🤏'), ('No idea', '❓')],
  ),
  QuizQuestion(
    step: OnboardingStep.triedBefore,
    prompt: 'Have you tried tracking before?',
    options: [
      ('Never', '🌱'),
      ('Stopped within a week', '⏱️'),
      ('Stopped after a few months', '📅'),
      ('Still doing it', '✅'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.obstacle,
    prompt: 'What usually stops you?',
    chapterEnd:
        "You've tried before and stopped. We'll keep this to one log a day.",
    options: [
      ('I forget', '🔔'),
      ('Too much typing', '⌨️'),
      ('I lose interest', '😴'),
      ("I don't like seeing it", '🙈'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.payment,
    prompt: 'How do you usually pay?',
    options: [('UPI', '📲'), ('Cash', '💵'), ('Card', '💳'), ('A mix', '🔀')],
  ),
  QuizQuestion(
    step: OnboardingStep.places,
    prompt: 'How many places do you spend from?',
    options: [
      ('One', '1️⃣'),
      ('Two', '2️⃣'),
      ('Three', '3️⃣'),
      ('Four or more', '4️⃣'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.smallCount,
    prompt: 'How many small payments do you make in a day?',
    options: [
      ('None', '0️⃣'),
      ('1-2', '🪙'),
      ('3-5', '🪙'),
      ('6 or more', '🪙'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.smallAmount,
    prompt: 'About how much is each one?',
    options: [('₹20', '₹'), ('₹50', '₹'), ('₹100', '₹'), ('₹200', '₹')],
  ),
  QuizQuestion(
    step: OnboardingStep.budgeting,
    prompt: 'Do you set a monthly budget?',
    options: [
      ('No', '🚫'),
      ('A rough one in my head', '🧠'),
      ('Yes, written down', '📝'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.overspend,
    prompt: "When do you find out you've overspent?",
    options: [
      ('Right away', '⚡'),
      ('At month end', '📅'),
      ('When money runs out', '🫙'),
      ("I don't find out", '❓'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.tightTime,
    prompt: 'When does money get tight?',
    chapterEnd: 'Knowing when it slips is the first fix.',
    options: [
      ('Never', '😌'),
      ('Last week', '📆'),
      ('Mid-month', '🌗'),
      ('Soon after payday', '💸'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.categories,
    prompt: 'Where does your money usually go?',
    multi: true,
    options: [
      ('Food & Dining', '🍽️'),
      ('Groceries', '🛒'),
      ('Vegetables', '🥕'),
      ('Savings & MFs', '📈'),
      ('EMI & Loans', '🧾'),
      ('Insurance', '📉'),
      ('Travel', '✈️'),
      ('Bills & Utilities', '💡'),
      ('Personal Care', '💅'),
      ('Entertainment', '🎬'),
      ('Healthcare', '🏥'),
      ('Learning', '🎓'),
      ('Pets', '🐶'),
      ('Sports', '🏀'),
      ('Others', '🧩'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.focus,
    prompt: 'Which one would you like to spend less on?',
    options: [],
  ),
  QuizQuestion(
    step: OnboardingStep.income,
    prompt: 'About how much comes in each month?',
    options: [
      ('Under ₹15,000', '💼'),
      ('₹15,000–₹30,000', '💼'),
      ('₹30,000–₹50,000', '💼'),
      ('₹50,000–₹1,00,000', '💼'),
      ('₹1,00,000 or more', '💼'),
      ('Prefer not to say', '🤐'),
    ],
  ),
  QuizQuestion(
    step: OnboardingStep.monthStart,
    prompt: 'When does your month start?',
    options: [('The 1st', '1️⃣'), ('Salary day', '📅')],
  ),
  QuizQuestion(
    step: OnboardingStep.dailyTime,
    prompt: 'How much time can you give this each day?',
    chapterEnd: 'That is enough to keep a running total.',
    options: [
      ('30 seconds', '⏱️'),
      ('1 minute', '⏱️'),
      ('5 minutes', '⏱️'),
      ('More than 5 minutes', '⏱️'),
    ],
  ),
];

QuizQuestion? questionFor(OnboardingStep step) {
  for (final question in quizQuestions) {
    if (question.step == step) return question;
  }
  return null;
}

/// Chapter note shown on the step after [answered], or null when it would be untrue.
String? chapterMessageAfter(OnboardingStep answered, QuizAnswers quiz) {
  final message = questionFor(answered)?.chapterEnd;
  if (message == null) return null;
  if (answered == OnboardingStep.obstacle) {
    final tried = quiz.triedBefore;
    if (tried != TriedBefore.quitInWeek && tried != TriedBefore.quitInMonths) {
      return null;
    }
  }
  return message;
}

OnboardingStep? previousQuizStep(OnboardingStep step) {
  final index = OnboardingStep.values.indexOf(step);
  if (index <= 0) return null;
  return OnboardingStep.values[index - 1];
}

SavingFor? savingForFrom(String label) => switch (label) {
  'Emergency fund' => SavingFor.emergency,
  'Trip' => SavingFor.trip,
  'Clear a debt' => SavingFor.debt,
  'Something I want' => SavingFor.purchase,
  'Family' => SavingFor.family,
  _ => null,
};

Money? savingTargetFrom(String label) => switch (label) {
  '₹500' => const Money.rupees(500),
  '₹1,000' => const Money.rupees(1000),
  '₹2,000' => const Money.rupees(2000),
  '₹5,000 or more' => const Money.rupees(5000),
  _ => null,
};

TrackingHabit? trackingFrom(String label) => switch (label) {
  "I don't" => TrackingHabit.none,
  'In my head' => TrackingHabit.memory,
  'Bank SMS' => TrackingHabit.bankSms,
  'Notes or a sheet' => TrackingHabit.notes,
  'Another app' => TrackingHabit.otherApp,
  _ => null,
};

LastMonth? lastMonthFrom(String label) => switch (label) {
  'Exactly' => LastMonth.exact,
  'Roughly' => LastMonth.rough,
  'No idea' => LastMonth.unknown,
  _ => null,
};

TriedBefore? triedFrom(String label) => switch (label) {
  'Never' => TriedBefore.never,
  'Stopped within a week' => TriedBefore.quitInWeek,
  'Stopped after a few months' => TriedBefore.quitInMonths,
  'Still doing it' => TriedBefore.still,
  _ => null,
};

Obstacle? obstacleFrom(String label) => switch (label) {
  'I forget' => Obstacle.forget,
  'Too much typing' => Obstacle.typing,
  'I lose interest' => Obstacle.interest,
  "I don't like seeing it" => Obstacle.avoidance,
  _ => null,
};

PaymentHabit? paymentFrom(String label) => switch (label) {
  'UPI' => PaymentHabit.upi,
  'Cash' => PaymentHabit.cash,
  'Card' => PaymentHabit.card,
  'A mix' => PaymentHabit.mix,
  _ => null,
};

Places? placesFrom(String label) => switch (label) {
  'One' => Places.one,
  'Two' => Places.two,
  'Three' => Places.three,
  'Two or three' => Places.few,
  'Four or more' => Places.many,
  _ => null,
};

int? smallCountFrom(String label) => switch (label) {
  'None' => 0,
  '1-2' => 1,
  '3-5' => 3,
  '6 or more' => 6,
  _ => null,
};

Money? smallAmountFrom(String label) => switch (label) {
  '₹20' => const Money.rupees(20),
  '₹50' => const Money.rupees(50),
  '₹100' => const Money.rupees(100),
  '₹200' => const Money.rupees(200),
  _ => null,
};

Budgeting? budgetingFrom(String label) => switch (label) {
  'No' => Budgeting.none,
  'A rough one in my head' => Budgeting.rough,
  'Yes, written down' => Budgeting.written,
  _ => null,
};

Overspend? overspendFrom(String label) => switch (label) {
  'Right away' => Overspend.rightAway,
  'At month end' => Overspend.monthEnd,
  'When money runs out' => Overspend.runsOut,
  "I don't find out" => Overspend.never,
  _ => null,
};

TightTime? tightFrom(String label) => switch (label) {
  'Never' => TightTime.never,
  'Last week' => TightTime.lastWeek,
  'Mid-month' => TightTime.midMonth,
  'Soon after payday' => TightTime.early,
  _ => null,
};

DailyTime? dailyTimeFrom(String label) => switch (label) {
  '30 seconds' => DailyTime.halfMinute,
  '1 minute' => DailyTime.oneMinute,
  '5 minutes' => DailyTime.fiveMinutes,
  _ => null,
};
