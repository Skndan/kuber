---
name: GoRouter Command Architecture
overview: Move Kuber to go_router with route-scoped Provider injection, then migrate each feature to repositories, use cases and command-driven ViewModels. The budget and transaction bugs are fixed test-first as their code moves.
todos:
  - id: checkpoint
    content: "Task 0: Record the baseline, branch, and commit the existing command-pattern work"
    status: pending
  - id: database
    content: "Task 1: Add joinable DatabaseService.write and the Isar test harness"
    status: pending
  - id: router
    content: "Task 2: Replace Navigator routes with go_router, ShellRoute tabs and session redirect"
    status: pending
  - id: di
    content: "Task 3: Provide ViewModels from routes with Provider and remove get_it"
    status: pending
  - id: session
    content: "Task 4: Migrate session and onboarding"
    status: pending
  - id: account-category
    content: "Task 5: Migrate account and category"
    status: pending
  - id: budget
    content: "Task 6: Migrate budget and fix nested transactions and partial category saves"
    status: pending
  - id: transaction
    content: "Task 7: Migrate transaction and fix duplicates, balances and budget updates"
    status: pending
  - id: home
    content: "Task 8: Migrate home dashboard"
    status: pending
  - id: profile
    content: "Task 9: Migrate profile, auth, settings and debug"
    status: pending
  - id: enforce
    content: "Task 10: Remove legacy base classes, add layering test, update README, run device checks"
    status: pending
isProject: false
---

# GoRouter, Provider DI and Command Architecture Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task by task.

**Goal:** Route the whole app through go_router, inject every ViewModel at its route with Provider, and give each feature View -> ViewModel (commands) -> use case -> repository -> service layers.

**Architecture:** Services, repositories and use cases are provided once, above the router. Each `GoRoute` creates and disposes its own ViewModel through a `ChangeNotifierProvider`. Views run commands and handle navigation and toasts. ViewModels never hold a `BuildContext`.

**Tech stack:** Flutter 3.44.9, go_router ^17.5.0, provider ^6.1.5, Isar 3.1.0+1, Supabase, existing `Command` / `Result`.

## Corrections to what I said earlier

- **go_router 17.5.0, not 18.x.** Version 18 detects `MaterialApp` from the new `material_ui` package, not Flutter's own, so this app would lose its Material page transitions.
- **`ShellRoute`, not `StatefulShellRoute`.** Tabs reload their data on every visit today. Keeping them alive would show stale budget numbers.
- **"Editing ignores a changed category" is not a user-facing bug.** The edit form has no way to change the category. The missing balance adjustment on edit is real.

## Global Constraints

- Every task ends with a building app and a passing gate: `flutter analyze --no-fatal-infos --no-fatal-warnings && flutter test`
- Isar classes in `lib/product/db/schema` stay where they are and serve as the domain models. No schema or generated-code changes.
- Only `data/` runs Isar or Supabase queries. `domain/` never imports Flutter, `data/` or `presentation/`.
- A use case exists only where it coordinates several repositories or holds a business rule. Plain reads and single saves go ViewModel -> repository.
- Inside `DatabaseService.write`, call `await link.load()` before reading `link.value`. An unloaded link does a synchronous read, which Isar rejects inside a transaction.
- Conventional Commits. Fixes get their own commit, separate from moves.
- Use `git mv` for moves and `package:kuber/...` imports in moved files.

## Target Structure

```text
lib/
  app/            app.dart, di/app_providers.dart, router/{routes,app_router,view_model_route}.dart
  core/           base, command, cache, extensions, enums, network, responsive, notifier
  product/        shared design system, Isar schemas, platform services
  features/
    session/      splash, app lock, tab shell
    onboarding/   intro, questions, category picker, finish screen
    account/  category/  budget/  transaction/  home/  profile/  debug/
      data/           repository implementations
      domain/         repository interfaces, use cases, value types
      presentation/   views, widgets, viewmodels
```

```mermaid
flowchart TD
  GoRoute -->|"creates and disposes"| ViewModel
  View -->|"runs Command"| ViewModel
  ViewModel --> UseCase
  ViewModel -->|"simple read or save"| Repository
  UseCase --> Repository
  Repository --> Service["Service: Isar, Supabase, device, prefs"]
  AppProviders -->|"context.read()"| GoRoute
```

---

### Task 0: Checkpoint the current work

- [ ] Run the gate and record the result. If it fails, stop and report before changing anything.
- [ ] Create branch `refactor/go-router-clean-architecture` from `dev`.
- [ ] Commit the existing uncommitted work: `refactor(core): add command pattern and page-owned view models`
- [ ] Copy this plan to `docs/superpowers/plans/2026-12-30-go-router-command-architecture.md` and commit: `docs: add go_router architecture plan`

### Task 1: Joinable transactions and a real Isar test harness

**Files:** modify [lib/product/db/db.dart](lib/product/db/db.dart). Create `lib/core/database/run_in_transaction.dart`, `test/support/test_database.dart`, `test/product/db/database_service_test.dart`.

**Produces:** `DatabaseService.withIsar(Isar)`, `DatabaseService.schemas`, `Future<T> write<T>(Future<T> Function())`, `DatabaseException`, `RunInTransaction`, `openTestDatabase()`.

- [ ] **Test harness**, using the native library already in the pub cache (macOS and CI's Linux x64):

```dart
Future<DatabaseService> openTestDatabase() async {
  final config = jsonDecode(
    File('.dart_tool/package_config.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final package = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'isar_flutter_libs');
  final root = Uri.parse(package['rootUri'] as String).toFilePath();
  await Isar.initializeIsarCore(libraries: {
    Abi.current(): Platform.isMacOS
        ? '$root/macos/libisar.dylib'
        : '$root/linux/libisar.so',
  });
  final dir = await Directory.systemTemp.createTemp('kuber_isar');
  final isar = await Isar.open(
    DatabaseService.schemas,
    directory: dir.path,
    name: 'test_${dir.path.hashCode}',
    inspector: false,
  );
  addTearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
  return DatabaseService.withIsar(isar);
}
```

- [ ] **Failing tests**

```dart
test('a nested write joins the outer transaction', () async {
  final db = await openTestDatabase();
  await db.write(() => db.write(() => db.account.put(Account()..name = 'Cash')));
  expect(await db.account.count(), 1);
});

test('a failure rolls back every joined write', () async {
  final db = await openTestDatabase();
  await expectLater(
    db.write(() async {
      await db.write(() => db.account.put(Account()));
      throw Exception('boom');
    }),
    throwsException,
  );
  expect(await db.account.count(), 0);
});
```

- [ ] **Implementation.** Move the schema list in `init()` to `static const schemas`, then add:

```dart
typedef RunInTransaction = Future<T> Function<T>(Future<T> Function() action);

class DatabaseException implements Exception {
  const DatabaseException(this.message);
  final String message;
  @override
  String toString() => 'DatabaseException: $message';
}

// In DatabaseService
DatabaseService.withIsar(Isar isar) : _isar = isar;

static const _writeZone = #kuberWriteTxn;

/// Runs [action] in a write transaction, joining the active one if present.
Future<T> write<T>(Future<T> Function() action) async {
  if (identical(Zone.current[_writeZone], _isar)) return action();
  try {
    return await runZoned(
      () => _isar.writeTxn(action),
      zoneValues: {_writeZone: _isar},
    );
  } on IsarError catch (error) {
    throw DatabaseException(error.message);
  }
}
```

`IsarError` is an `Error`, so `Command` does not catch it today. Converting it here lets commands report database failures.

- [ ] Gate, then commit: `feat(database): support joinable write transactions`

### Task 2: Replace Navigator routes with go_router

**Files:** create `lib/app/router/routes.dart`, `lib/app/router/app_router.dart`, `test/app/router/session_redirect_test.dart`. Modify [pubspec.yaml](pubspec.yaml), [lib/main.dart](lib/main.dart), [lib/view/root.view.dart](lib/view/root.view.dart), [lib/core/base/base_model.dart](lib/core/base/base_model.dart) and every file below that navigates. Delete `router_service.dart`, `router_interface.dart`, `router_generator.dart`, `route_constant.dart`, `bottom_provider.dart` and the unused `test/mocks/`.

**Produces:** `Routes`, `createRouter({required bool Function() isLoggedIn})`, `sessionRedirect(...)`. `get_it` still builds ViewModels until Task 3.

- [ ] Add `go_router: ^17.5.0`. Define these paths:
  - Public: `/`, `/onboarding`, `/question`, `/question/categories`, `/question/done`, `/debug/notification-probe`
  - Tabs: `/home`, `/transactions`, `/accounts`, `/budget`
  - Pages: `/transaction/form`, `/transaction/detail`, `/account/form`, `/budget/form`, `/budget/detail`, `/category`, `/category/form`
  - Profile: `/profile` plus `/user`, `/security`, `/settings`, `/feedback`, `/faq`, `/about`, `/logout` below it
- [ ] **Failing redirect tests:** logged in at `/` -> `/home`; logged in at `/budget` -> null; logged out at `/home` -> `/`; logged out at `/question` -> null.

```dart
String? sessionRedirect({required bool isLoggedIn, required String location}) {
  if (isLoggedIn) return location == Routes.root ? Routes.home : null;
  return Routes.public.contains(location) ? null : Routes.root;
}
```

- [ ] **Router.** Tabs sit in a `ShellRoute` with `NoTransitionPage`. Everything else is a top-level route, so it covers the bottom bar.

```dart
GoRouter createRouter({required bool Function() isLoggedIn}) => GoRouter(
  initialLocation: Routes.root,
  redirect: (_, state) => sessionRedirect(
    isLoggedIn: isLoggedIn(),
    location: state.matchedLocation,
  ),
  errorBuilder: (_, _) => const NotFoundView(),
  routes: [
    ShellRoute(
      builder: (_, state, child) =>
          RootView(location: state.matchedLocation, child: child),
      routes: tabRoutes,
    ),
    ...pageRoutes,
  ],
);
```

- [ ] Make `MarkApp` stateful, so the router is created once in `initState` and disposed with it. Switch to `MaterialApp.router`.
- [ ] In `RootView`, derive the selected tab from `location`, render `child`, and call `context.go(...)` on tap. `HomeView.onTap` becomes `context.go(Routes.transactions)`.
- [ ] Convert each call site:
  - `RouterService.pushTo` -> `context.push`
  - `pushAndReplace` -> `context.pushReplacement`
  - `pushAndClear` -> `context.go`
  - `Navigator.push(MaterialPageRoute(...))` -> `context.push(path, extra: value)`
  - `Navigator.pop` stays inside dialogs and bottom sheets
- [ ] Pass `Transaction`, `BudgetDetails`, `Account` and `Category` as typed `extra`. Detail routes redirect to `/home` when `extra` is missing.
- [ ] Keep `fullscreenDialog: true` for the transaction, account and category forms, feedback, about and logout.
- [ ] Add `useRootNavigator: true` to the filter sheet in `transaction.view.dart` and to `category.sheet.dart`. Otherwise they open underneath the bottom bar.
- [ ] In `yay.view.dart`, check `mounted` before the delayed `context.go(Routes.home)`.
- [ ] In `danger_zone.card.dart`, set `Pref.isLoggedIn` to false after clearing data. Otherwise the redirect sends the user straight back to Home.
- [ ] `NotificationService.isNotificationLaunchedApp()` has no callers. Replace it with `Future<String?> launchRoute()`, which returns the route without navigating.
- [ ] Widget test: with a fake tab list, tapping each tab shows that page, and a pushed page hides the bottom bar.
- [ ] Gate, then commit: `refactor(router): replace navigator routes with go_router`

### Task 3: Provide ViewModels from routes

**Files:** create `lib/app/router/view_model_route.dart`, `lib/app/di/app_providers.dart`, `test/app/router/view_model_route_test.dart`. Modify [lib/core/base/base_state.dart](lib/core/base/base_state.dart), `app_router.dart`, `main.dart`. Rewrite `base_state_test.dart` and the splash test. Delete [lib/locator.dart](lib/locator.dart), `provider_list.dart` and the `get_it` dependency.

- [ ] **Failing tests:** a route creates its ViewModel once across rebuilds, disposes it once when popped, and two pushes of the same route get separate instances.
- [ ] **Route helper**

```dart
GoRoute viewModelRoute<M extends BaseModel>({
  required String path,
  required Create<M> create,
  required Widget Function(BuildContext, GoRouterState) builder,
  bool fullscreenDialog = false,
  bool isTab = false,
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  redirect: redirect,
  pageBuilder: (context, state) {
    final child = ChangeNotifierProvider<M>(
      create: create,
      child: Builder(builder: (context) => builder(context, state)),
    );
    return isTab
        ? NoTransitionPage<Object?>(key: state.pageKey, child: child)
        : MaterialPage<Object?>(
            key: state.pageKey,
            fullscreenDialog: fullscreenDialog,
            child: child,
          );
  },
);
```

- [ ] **BaseState** reads the model and no longer disposes it. Existing `model.` usage in all 15 views keeps working.

```dart
@override
void initState() {
  super.initState();
  model = context.read<M>();
  model.addListener(_onModelChanged);
}

@override
void dispose() {
  model.removeListener(_onModelChanged);
  super.dispose();
}
```

- [ ] `appProviders(...)` returns services first, then repositories, use cases and notifiers, so each layer can `context.read()` the one above. In this task it holds services plus `ThemeNotifier`.
- [ ] Wrap the shell builder in a provider for its ViewModel. Provide `CardViewModel` inside the `/home` route.
- [ ] Gate, then commit: `refactor(di): scope view models to routes with provider`

---

## Feature migration recipe (Tasks 4 to 9)

Each task follows these steps, and lists only what is specific to it:

1. Write repository tests against `openTestDatabase()` and use case tests, and watch them fail.
2. Add the interface in `domain/`, the implementation in `data/`, and register both in `app_providers.dart`.
3. Inject dependencies through the ViewModel constructor and wire them in the route's `create`.
4. Turn every async ViewModel action into a `Command`. Move the form key, toasts, dialogs and navigation into the view.
5. `git mv` the files, fix imports, run the gate, commit.

The view side always looks like this:

```dart
await model.save.execute(account);
if (!context.mounted) return;
if (model.save.completed) {
  showToast('Account saved');
  context.pop();
} else {
  showToast('Failed to save account');
}
```

Existing toast wording is kept. `showToast` goes in `lib/product/components/ui/toast.dart`.

### Task 4: Session and onboarding

**Moves:** splash and root views to `features/session`; `lib/view/onboarding`, `lib/view/questionaire` and `analytics.consent.view.dart` to `features/onboarding`; `ConsentService` and `SMSService` to `product/service`. Delete the empty `ConsentViewModel`.

```dart
abstract interface class SessionRepository {
  int get userId;
  bool get isLoggedIn;
  Future<void> start({required int userId, required String suid});
  Future<void> markLoggedIn();
  Future<void> clear();
}

abstract interface class UserRepository {
  Future<User?> get(int id);
  Future<User?> findByDeviceId(String deviceId);
  Future<int> save(User user);
}

abstract interface class CategoryRepository {
  Stream<List<Category>> watchAll(int userId);
  Future<List<Category>> getAll(int userId);
  Future<void> save(Category category, {required int userId});
  Future<void> saveAll(List<Category> categories, {required int userId});
}
```

- [ ] `StartSessionUseCase`: reuse the user for this device, or create an anonymous one. Test both.
- [ ] `UnlockAppUseCase`: wraps a new `AppLockService` around `local_auth` and returns `notRequired`, `unlocked` or `locked`. The shell view shows the lock dialog.
- [ ] `CompleteOnboardingUseCase`: saves the persona and dashboard choices, marks the session logged in, and returns the starter categories. Move `configureDashboard` and both category maps into `onboarding/domain`.
- [ ] Split `SplashViewModel` into `SplashViewModel` and `ShellViewModel`.
- [ ] Pass `SessionRepository.isLoggedIn` to `createRouter`. The Task 2 change in `danger_zone.card.dart` now calls `SessionRepository.clear()`.
- [ ] Commit: `refactor(session): add session and onboarding use cases`

### Task 5: Account and category

```dart
abstract interface class AccountRepository {
  Stream<List<Account>> watchAll(int userId);
  Future<List<Account>> getAll(int userId);
  Future<void> save(Account account, {required int userId});
  Future<void> adjustBalance(int accountId, double delta);
}
```

- [ ] When editing, update the existing object instead of building a new one, so `createdAt` survives. Test it.
- [ ] Remove the `SupabaseSync` mixin. Its `sync` method does nothing.
- [ ] No use cases here: these are single-repository saves.
- [ ] Commit: `refactor(account): move account and category data behind repositories`

### Task 6: Budget

**Moves:** split `budget.service.dart` into `IsarBudgetRepository` and the use cases below. Move `BudgetDetails`, `CategoryWiseBudget` and `CategoryBudgetData` to `budget/domain`.

```dart
abstract interface class BudgetRepository {
  Stream<List<Budget>> watchTemplates(int userId);
  Future<List<Budget>> getTemplates(int userId);
  Future<int> saveTemplate(Budget budget, {required int userId});
  Future<List<BudgetDetails>> getActive(DateTime date, {required int userId});
  Future<UserBudget?> findPeriodBudget(int budgetId, {required DateTime start, required DateTime end});
  Future<int> savePeriodBudget(UserBudget budget, {required int templateId, required int userId});
  Future<void> addSpend({required int userBudgetId, required int categoryId, required double amount});
  Future<void> setSpent(int userBudgetId, double spent);
  Future<void> saveCategory(int userBudgetId, CategoryBudgetData data, {required double spent, required int userId});
  Future<void> removeCategory(int userBudgetId, int categoryId);
}
```

- [ ] Replace the two duplicated period switches with one tested function, `budgetPeriodRange(String period, DateTime date)`, using the midnight-based version from `setupUserBudgets`.
- [ ] `SaveBudgetUseCase`: save the template and create or update its period budget in one transaction.
- [ ] `ApplyTransactionToBudgetsUseCase`: create missing period budgets, then add the amount to each active budget that tracks the category.
- [ ] `SaveBudgetCategoriesUseCase`: apply removals, updates and additions in one transaction.
- [ ] Give the old `TransactionViewModel` the new use case so the app builds until Task 7. Remove the unused `BudgetService` field from `CardViewModel`.
- [ ] Commit: `refactor(budget): move budget logic into use cases`
- [ ] **Fix 1, test first:** saving an existing current-period budget updates `planned` instead of throwing on a nested transaction. Commit: `fix(budget): save edits to an active budget`
- [ ] **Fix 2, test first:** removing one category while adding another applies both changes. Today the method returns after the first removal. Commit: `fix(budget): apply all category changes together`

The refactor commit keeps the old behavior where a fix follows, so each fix's test fails before it and passes after.

### Task 7: Transaction

```dart
class TransactionDraft {
  const TransactionDraft({
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.createdAt,
    this.description,
    this.merchant,
    this.paymentMode,
  });
  factory TransactionDraft.fromForm(Map<String, dynamic> form);
  // fields as above
}

abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchAll(int userId);
  Stream<List<Transaction>> watchRecent(int userId, {int limit = 5});
  Future<Transaction?> get(int id); // links loaded
  Future<List<Transaction>> getBetween(DateTime start, DateTime end, {required int userId});
  Future<Transaction> create(TransactionDraft draft, {required int userId});
  Future<Transaction> update(int id, TransactionDraft draft);
}
```

- [ ] `fromForm` holds the existing amount clean-up and date fallback. Test `₹1,250.50`, a missing date and an invalid date.
- [ ] **Failing tests** for `CreateTransactionsUseCase` and `UpdateTransactionUseCase`, using a seeded user, account (balance 1000), debit category and budget:

```dart
test('creates one transaction and updates balance and budget', () async {
  await create([draft(amount: 200)]);
  expect(await db.transaction.count(), 1); // was 2
  expect((await db.account.get(accountId))!.balance, 800);
  expect((await db.userBudget.get(userBudgetId))!.spent, 200);
});

test('applies every transaction in a batch to budgets', () async {
  await create([draft(amount: 200), draft(amount: 50, categoryId: food)]);
  expect((await db.userBudget.get(userBudgetId))!.spent, 250);
});

test('editing the amount moves balance and budget by the difference', () async {
  final id = await seedTransaction(amount: 200);
  await update(id, draft(amount: 300));
  expect((await db.account.get(accountId))!.balance, 700);
  expect((await db.userBudget.get(userBudgetId))!.spent, 300);
});

test('rolls back everything when one draft fails', () async {
  await expectLater(
    create([draft(amount: 200), draft(amount: 50, accountId: missing)]),
    throwsException,
  );
  expect(await db.transaction.count(), 0);
  expect((await db.account.get(accountId))!.balance, 1000);
});
```

- [ ] **Create use case**

```dart
Future<void> call(List<TransactionDraft> drafts) => _runInTransaction(() async {
  final userId = _session.userId;
  for (final draft in drafts) {
    final tx = await _transactions.create(draft, userId: userId);
    final type = tx.category.value?.type;
    await _accounts.adjustBalance(draft.accountId, balanceDelta(type, draft.amount));
    await _applyToBudgets(
      userId: userId,
      categoryId: draft.categoryId,
      amount: draft.amount,
      date: draft.createdAt,
    );
  }
});

double balanceDelta(CategoryType? type, double amount) => switch (type) {
  null => 0,
  CategoryType.credit => amount,
  _ => -amount,
};
```

- [ ] **Update use case:** in one transaction, load the old transaction, reverse its balance and budget effect, save the draft, then apply the new effect. Return the updated transaction. `create` and `adjustBalance` throw when the account is missing.
- [ ] Preselect the account by real id (`accountList.first.id`) instead of the hardcoded `1`, and preselect the transaction's own account when editing.
- [ ] Move form patching into the view, in a post-frame callback. The form does not exist until `step` becomes 1.
- [ ] After an edit, `context.pushReplacement(Routes.transactionDetail, extra: updated)`. After a create, `context.pop()`.
- [ ] Commits: `refactor(transaction): move saves into use cases`, then `fix(transaction): keep balances and budgets in sync`

### Task 8: Home

- [ ] `GetBudgetSummaryUseCase` returns `BudgetSummary?` with `planned`, `remaining`, `spentToday` and `dailyAverage`. Null means no budget, and the view shows the existing toast.
- [ ] `HomeViewModel` exposes the account, budget-template and recent-transaction streams, so `AccountCallout`, `BudgetCallout` and `RecentTransaction` take their data as parameters.
- [ ] Replace the lookup inside `Content` with a pure `cardContentFor(String persona)`.
- [ ] Commit: `refactor(home): load dashboard data through use cases`

### Task 9: Profile and debug

- [ ] Add an `AuthUser` value type and an `AuthRepository` over Supabase: `Stream<AuthUser?> watchUser()`, `signInWithGoogle()`, `signOut()`, `deleteRemoteData()`. The shell, home and user views use its stream instead of the `supabase` global.
- [ ] Add `FeedbackRepository` (feedback and ratings), `ProfileSyncRepository` (remote user lookup and upsert) and `SettingsRepository` (app lock, budget alert, reminders).
- [ ] `SignInWithGoogleUseCase`: sign in, update the local user, then sync. This replaces `setupAuthListener`, whose subscription is never cancelled. Throw `Exception` instead of strings, so `Command` catches failures.
- [ ] `DeleteLocalDataUseCase`: clear Isar, then the session.
- [ ] Move `danger_zone.card.dart` and `subscription.cta.dart` from shared components into the profile feature, since both read user data.
- [ ] `ThemeNotifier` takes `LocalManager` and passes the saved theme to `MaterialTheme`, which stops reading preferences itself.
- [ ] Move `lib/view/debug` to `features/debug`. Keep it limited to the dev flavor.
- [ ] Commit: `refactor(profile): move auth, feedback and settings behind repositories`

### Task 10: Lock in the structure

- [ ] Delete `BaseViewModel`, the global `db` and `supabase` getters, and the empty `lib/view`.
- [ ] Add `test/architecture/layering_test.dart`, which scans `lib/features` and fails on:
  - `presentation/` importing `package:isar`, `product/db/db.dart`, `supabase_flutter` or any `data/` folder
  - `domain/` importing `package:flutter`, `data/` or `presentation/`
  - `MaterialPageRoute` or `get_it` anywhere in `lib`
- [ ] Add a short Architecture section to [README.md](README.md): the layers, when to add a use case, and how to add a route.
- [ ] Gate, plus a dev build: `flutter build apk -t lib/main_dev.dart --flavor dev --dart-define-from-file=env/dev.json --debug`
- [ ] Commit: `test(architecture): enforce layer boundaries`

## Manual check on a device

- [ ] Fresh install: splash, onboarding, questions, categories, Home. Restart lands on Home.
- [ ] Switch all four tabs. Open the filter and budget category sheets and confirm they cover the bottom bar.
- [ ] Add an account, category and budget. Add a two-category transaction, edit it, and check the balance and budget.
- [ ] Turn on app lock and restart. Sign in with Google and sign out.
- [ ] Delete local data and confirm it returns to the splash screen.

## Extra fixes I found while planning

These go beyond the bugs you approved, but sit in code being rewritten. Say so if you want any left out:

- Multi-category saves only update budgets for the last transaction (Task 7).
- The default account is hardcoded to id 1 (Task 7).
- Changing budget categories stops after the first removal (Task 6).

## Not included

- Removing ownerless duplicate transactions already on users' devices. New ones stop, and lists already hide the old ones.
- Budget dates: end dates are stored as midnight, so daily budgets and the last day of a period miss transactions made later that day.
- Category limits do not carry into a new budget period.
- Real Supabase data sync.
