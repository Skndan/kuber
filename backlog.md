# Kuber: launch plan and backlog

Updated 31 Dec 2026 (added K-31 to K-54). Based on a read of the code on `dev`, one analyzer and test run, and the store, RBI and NPCI rules linked at the bottom. Nothing here has been implemented yet.

## The plan in short

1. **Republish on Android first, with bank notification capture and without login, sync or SMS.** Login, sync and SMS add review risk or weeks of work.
2. **Fix the base before adding features.** The current database can't ship on Play, and saving a budgeted expense fails partway through.
3. **Check early which bank and UPI apps actually notify for payments.** That result decides how much v1.0 can promise. The organization Play account needs no 14-day closed test, so testing runs on the internal track for as long as we choose.
4. **Then ship one big thing per release:** more capture sources, sync, iOS, family.

### What "10x" means here

FinArt already reads SMS, email and notifications and has family sync, but it is paid after a 5-day trial. Fold charges ₹349/month. "We also track SMS" won't win. These can:

| Promise | How we measure it |
| --- | --- |
| Catches small payments that SMS trackers miss | At least 90% of a tester's bank payments captured once email is added in v1.1. Set the v1.0 target after K-30 |
| Fastest manual entry | Expense saved in 3 taps, under 5 seconds |
| Little typing | Most expenses saved with one tap or none. Set the number after K-30 |
| Really yours | Home cards, tabs, categories and budget periods can all be changed |
| Nothing locked | No paid features, no limits, no ads |
| Private and offline | Everything works in airplane mode; raw notification, SMS and email text never leaves the phone |

## What changes from your original list

| Your idea | What I found | What we do |
| --- | --- | --- |
| 13. Open the UPI app by intent and read the result | NPCI tells UPI apps not to allow person-to-person intent payments, or intents to unverified offline merchants. Developers report GPay, PhonePe, Paytm and BHIM rejecting them. | Drop it. Read the payment notification. As a fallback, "Pay & log" opens the UPI app normally, then asks for the amount when you return. |
| 4. SMS tracking | Play lists budget apps as an eligible SMS exception, subject to approval. But from 1 Jan 2027 banks may stop SMS for payments of ₹500 or less. HDFC (UPI) stops on 1 Jan, ICICI on 7 Jan. | Start with app notifications in v1.0. Add SMS and bank email in v1.1. RBI requires email alerts for all amounts when the bank has your address. |
| 1. Move to Neon | No sync exists today; both sync functions are empty stubs. There is nothing to migrate. | Remove Supabase now. Add Neon with sync in v1.2. |
| 2. Remove the login at the start | The code doesn't force one. "Start Now" creates a local anonymous user. | Remove the leftover Supabase login for v1.0. It returns as optional with sync. |
| 11. The ViewModel can't control dispose | Partly true. `BaseView` does call `model.dispose()`, but the page's `State` can't reach the model, so controllers and model have separate lifecycles. | Your fix is right: a `BaseState` that owns the model. 15 usages to move. |
| 3. No gates | `subscription.dart` still describes limits: 3 budgets, 30-day history. | Delete them. Supporters get a thank-you, not features. |

## Problems found that were not on your list

| # | Problem | Where | Why it matters |
| --- | --- | --- | --- |
| A | **The signing password is in a public GitHub repo** | `android/app/build.gradle.kts:40,42` | The keystore file was never committed, but the password must be treated as leaked |
| B | **Isar can't ship on Play** | `isar_flutter_libs 3.1.0+1` uses 4 KB alignment | Play requires 16 KB support for this target level, and blocks non-compliant updates from **1 Feb 2027** |
| C | **Saving an expense in a budgeted category fails partway** | `budget.service.dart` opens a transaction inside another, which Isar rejects | The expense is saved but the budget isn't updated and the form stays open, so people will save twice |
| D | Every new expense writes a second, orphan row | `transaction.viewmodel.dart:367-376` | Bad data that sync would copy everywhere |
| E | Editing an expense doesn't correct the account balance or save a category change | `transaction.viewmodel.dart:226-268` | Wrong balances |
| F | The home charts are pictures, not data | `home.view.dart`, `light-bar.png`, `light-pie.png` | Misleading, and a store review risk |
| G | Onboarding answers for the dashboard are saved but never used | `dashboardWidgets`, `bottomNavMenus` | The customization you want is half built |
| H | A red "You are offline" bar stays up while offline | `base_model.dart:60-70` | Wrong message for an offline-first app |
| I | Privacy and Terms links go to `yourdomain.com` and `google.com` | `splash.view.dart`, `settings.dart` | Store rejection |
| J | Both existing tests fail | `test/splash_screen` | There is no safety net today |
| K | About 25 MB of oversized PNGs | `assets/image` | Slow, large download |

---

## Order of work

"My time" is a rough estimate of my own working time, including builds and test runs. It excludes your reviews, your phone testing and store waits.

| Release | Goal | Your points | My time | Waiting on others |
| --- | --- | --- | --- | --- |
| R0 | Safe repo, working release build, notification check | 4, 13 | ~30 min | You: key reset, accounts, a few days of real payments |
| R1 | Solid base, internal test build | 2, 5, 10, 11 | ~1.25 h | - |
| R2 | **v1.0 live on Play** | 3, 4, 6, 7, 8, 9, 13 | ~2 h | At least 3 days of device testing, then Play review |
| R3 | v1.1 more capture sources | 4, 13 | ~45 min | SMS declaration review; Gmail verification can take several weeks |
| R4 | v1.2 backup and sync on Neon | 1 | ~1.25 h | - |
| R5 | v1.3 iOS | 4, 10 | ~45 min | Apple review |
| R6 | v2.0 family budgets | 12 | ~1 h | - |

About 7.5 hours of my work in total, not counting anything from K-31 onward. Wave 2 (K-36 onward) is not in this table. Before v1.0, the calendar depends mostly on collecting real payment notifications and testing on real phones.

---

## R0: Make it safe

- [x] **K-01 Reset the upload key** (A)
  - Balaji: make the repo private. Create a new upload keystore with a new password and request an upload key reset in Play Console now, so the wait overlaps with development.
  - Google keeps the app signing key, so existing users can still update.
  - Read the password only from the environment or an ignored `key.properties`, with no fallback in code.
  - *Done when:* no secret is in the current code and Play accepts a build signed with the new key.
- [x] **K-02 Check Play Console and open the accounts** (Balaji)
  - Note the highest version code ever uploaded, the number of active installs, and any open policy warnings. `pubspec.yaml` is still at version code 1.
  - Open RevenueCat, Mixpanel and Shorebird. Ask a handful of people with different banks to help test.
- [x] **K-03 Release build and CI**
  - Commit or drop the pending Android and iOS changes. Fix `ProdEnvironment`, which reports itself as `dev`.
  - Keep the package name `com.skndan.kuber` and set a version code above the last one uploaded.
  - Replace the unrelated llama.cpp workflow with analyze, test and a release build.
  - *Done when:* CI is green and the prod app bundle installs on a phone.
- [ ] **K-30 Check which payments produce a notification** (points 4 and 13)
  - A small dev-only listener records the app, title, text and time of notifications from chosen bank and UPI apps, and from the email app for bank senders. It stays on the phone.
  - Balaji and a few testers make real payments, including some of ₹500 or less, and compare the log with their UPI history.
  - *Done when:* we know, per app, whether outgoing payments notify, whether the text has the amount and payee, and whether Android hides it. These samples become the parser tests.

## R1: Solid base

- [x] **K-04** `BaseState` **owns the ViewModel** (point 11, H)
  - `abstract class BaseState<W extends StatefulWidget, M extends BaseModel> extends State<W>` creates, initializes and disposes the model. Move all 15 usages and delete `BaseView`.
  - Move connectivity out of `BaseModel` and remove the offline bar.
  - *Done when:* a test proves each model is disposed exactly once.
- [x] **K-05 Replace Isar with Drift (SQLite)** (B)
  - Do it now, before new features depend on Isar.
  - People who installed the earlier release still get updates. If K-02 shows active installs, copy their Isar data into Drift once on first launch, drop the orphan rows from D, and recalculate balances and budgets.
  - Prepare for sync: UUID ids, money as integer paise, `updated_at`, `deleted_at`.
  - *Done when:* Isar is gone and every native library in the bundle is 16 KB aligned.
- [x] **K-06 Rewrite the money logic** (C, D, E)
  - One service saves an expense, its balance change and its budget effect in one transaction. Calculate "spent" from expenses instead of storing a running total.
  - *Done when:* create, edit, delete and category change all leave correct balances and budgets.
- [x] **K-35 Transaction types** (do with K-05 and K-06)
  - Expense, income, transfer and refund. Self-transfers, card bill payments, wallet top-ups, ATM withdrawals and money moved into investments are not spending. A refund reduces its original category.
  - Without this, automatic capture will overstate spending.
  - Plan the Drift schema for recurring items, loans, cards and holdings now, so wave 2 doesn't force a hard migration.
  - Wave 2 schema, added later without changing existing rows:
    - `recurring_items`: account, category, amount, schedule, next due. Later, a nullable `transactions.recurring_item_id`.
    - `loans` and `cards`: one row per account, keyed by `account_id`. EMIs and bill payments are transfers plus an interest expense.
    - `holdings`: belongs to an investment account. Buying is a transfer into that account.
  - *Done when:* a card purchase followed by paying the card bill counts the spend once.
- [x] **K-07 Test suite** (point 5, J)
  - Written before the code in K-05 and K-06. Unit tests for money, budgets and periods; database tests in memory; widget tests for the main forms; one integration test from first open to first expense.
  - *Done when:* CI blocks on failure and money and budget code has at least 90% line coverage.
- [x] **K-08 Clean startup, no login** (point 2)
  - Remove Supabase and Google sign-in. Send feedback by email and ratings through the store.
  - Remove unused permissions: location and full-screen intent. Fix the duplicate crash handlers.
  - Remove freeRASP for v1.0: nothing in the app acts on its findings, and its certificate hash would need to match the Play signing key.
  - *Done when:* a fresh install opens in airplane mode and saves an expense.
- [x] **K-09 Shorebird and internal test build** (point 10, I, K)
  - Add Shorebird before the first new store build, since only builds made with it can be patched. Patches cover Dart code, not Kotlin or Swift.
  - Publish a real privacy policy and terms. Fill in Data safety. Shrink the images.
  - *Done when:* a phone has the app from Play's internal track and one test patch has reached it.

**Gate:** no feature work until K-05 to K-07 are green.

## R2: v1.0 on Play

These go to the internal test track as they are finished.

- [ ] **K-10 Reliable reminders** (point 7)
  - Causes found in the code:
    - Turning the switch on schedules nothing until you also change the time.
    - The alarm isn't allowed to fire while the phone is idle.
    - Taps use inline callbacks, but the plugin needs static or top-level ones, so "Log Now" does nothing.
    - The Budget Alerts switch only saves a setting.
  - Fix these, reschedule on every app start, add a "send a test reminder" button and help for phones that kill background apps. "Log Now" opens quick add.
  - *Done when:* reminders arrive for 3 days running on Pixel, Samsung and Xiaomi or similar.
- [ ] **K-11 Real, customizable home** (F, G)
  - Real charts. Show, hide and reorder cards and tabs, starting from the onboarding answers.
- [ ] **K-19 Bank and UPI notification capture (Android)** (points 4 and 13)
  - Opt-in. An explanation screen comes before Android's notification access setting, and the user picks which bank and UPI apps Kuber may read.
  - A Kotlin `NotificationListenerService` checks the app first and drops every other app without reading its text. It queues accepted notifications on disk, so capture works while Kuber is closed, and reconnects after app updates.
  - Leave out messaging apps. Play forbids getting SMS data through other APIs, so SMS waits for K-20.
  - Add bank email previews from the email app only if K-30 shows they are useful and the user opts in separately.
  - Test builds go through adb or Play's internal track. In India, Play Protect blocks APKs with this feature when installed from a browser or chat app.
  - Name the feature in the privacy policy and the Play listing, and keep a short demo video ready for review.
  - *Done when:* payments are captured with Kuber closed and after a reboot on Pixel, Samsung and Xiaomi or similar.
- [ ] **K-18 Shared capture pipeline**
  - Source, then parser, then duplicate check, then a "Review" inbox. One payment reported by both the UPI app and the bank app becomes one expense. SMS and email plug into the same pipeline in v1.1.
  - Runs on the phone. OTPs, promotions and payment requests are ignored and never stored. Raw text is deleted after review and never reaches logs or Crashlytics.
  - Keep parsing rules in Dart, so a bank's new wording can be fixed with a Shorebird patch.
  - *Done when:* every anonymized sample from K-30 parses correctly in tests, and an unrecognized payment alert lands in the inbox.
- [ ] **K-31 No-typing payments**
  - After K-18 reads a payment, Kuber posts its own notification, such as "₹240 · Chai Point · Food", with Save and Change buttons. Hide the amount and payee on the lock screen.
  - Remember the category chosen for each payee. After the same choice 3 times, save without asking and list it under "Added automatically", with undo. These are simple rules on the phone, not AI.
  - Delete the raw notification text once the expense is saved.
  - *Done when:* a new payee takes one tap, a known payee takes none, and undo restores balances and budgets.
- [x] **K-12 Quick add and "Pay & log"** (point 13)
  - Home-screen widget and quick-settings tile for cash and missed payments. "Pay & log" opens your UPI app, then asks for the amount when you return, unless a notification already captured it.
  - Delete `flutter_upi.dart`, which has no native code behind it.
- [x] **K-34 One-tap cash expenses**
  - Add buttons to the K-12 widget for the user's most repeated entries, such as "Tea ₹15", built from their history.
  - *Done when:* a repeat cash expense is logged from the home screen in one tap.
- [x] **K-13 Onboarding journey** (point 9)
  - Goal, persona, categories, first account, automatic capture, first budget, **first expense**, reminder time, then the finished home screen.
  - Every step can be skipped and is saved. Ask for a permission only at the step that needs it. No paywall here.
  - *Done when:* a new user has logged a real expense before reaching home.
- [ ] **K-14 Analytics** (point 8)
  - One `AnalyticsService` sends the same events to Mixpanel and GA4. Crashlytics is already partly wired. Respect the user's consent choice.
  - Start with about 12 events: onboarding steps, first expense, expense added (by source), budget created, reminder opened, support screen viewed, support purchased.
  - **Never send amounts, merchants, account names or message text.** A test enforces this.
- [ ] **K-15 Support Kuber** (points 3 and 6)
  - RevenueCat with three one-time amounts. Apple's rules explicitly allow tips by in-app purchase; a subscription must give ongoing value, which is harder to argue with nothing locked.
  - Ask only after a good moment, such as a budget met. Never in the first 14 days, at most once every 90 days, always easy to close. Permanent entry in Profile.
- [ ] **K-16 Export and restore**
  - Encrypted backup file plus CSV. Without sync, this is the only protection if a phone is lost.
- [ ] **K-17 Launch**
  - Listing and screenshots. Release the update with a staged rollout (10%, 50%, 100%) and set the app back to Published under Advanced settings, App availability.
  - *Go only if:* crash-free users are at least 99.5%, no open money bug, reminders pass K-10 and capture passes K-19.

## R3: v1.1 more capture sources (points 4 and 13)

All sources feed the K-18 pipeline. One payment seen by more than one source must become one expense. Grow the test set to at least 200 anonymized real messages.

- [ ] **K-20 SMS (Android)**
  - Opt-in, with the Play permissions declaration and a demo video. The current receiver is unused and logs full message text; rewrite it.
  - SMS also fills in history from before Kuber was installed. Ship it in its own release, so a rejection doesn't block other work.
- [ ] **K-21 Bank email through Gmail**
  - Read-only and processed on the phone. Gmail reading is a restricted permission and needs Google's verification. On-device apps may avoid the yearly paid security assessment.
  - **Risk:** syncing Gmail-derived expenses to our server in R4 could remove that exemption. Settle this with Google during verification; if needed, keep those expenses out of sync.
- [ ] **K-32 Share a payment screenshot or bill**
  - Kuber appears in Android's share sheet. Text is read on the phone, and the amount, payee, date and UPI reference go to the Review inbox. Kuber keeps no copy of the image.
  - Start with success screens from GPay, PhonePe, Paytm and BHIM. Paper bills come later, as they are harder to read reliably.
  - Measure how much the on-device text recognition adds to app size.
  - Move this into v1.0 if K-30 shows that major UPI apps don't notify for outgoing payments.
  - *Done when:* sample screenshots from all four apps give the right amount and payee in tests.
- [ ] **K-33 Statement catch-up**
  - Pick a CSV, Excel or PDF bank statement. Match each line against what is already logged and send only the missing ones to Review. Start with 2 or 3 banks. A PDF password is used on the phone and never stored.
  - Gives a new user history on day one and shows how many payments capture missed.
  - FinArt already imports PDF statements as a paid feature, so our difference is that it is free.
  - K-32 and K-33 need no new permission, so they can ship before K-20 clears review.
  - *Done when:* importing the same file twice adds nothing, and every debit line is either matched or waiting in Review.

## R4: v1.2 sync on Neon (point 1)

- [ ] **K-22 API and database**
  - The app never connects to Neon directly, because that would put database credentials in the app. A small Cloudflare Worker sits between them and checks that each user reaches only their own rows.
- [ ] **K-23 Offline queue and sync**
  - Each change and its queue entry are saved together, then sent when online, with retries that can't create duplicates. Latest edit wins; deletes sync too.
  - *Done when:* tests pass for two phones editing offline, a dropped connection mid-sync, a wrong phone clock, and 10,000 expenses.
- [ ] **K-24 Optional sign-in**
  - Offered only when someone turns on backup. Existing local data is kept and uploaded.
  - Declare financial info in Play's Data safety form once captured expenses can sync.
  - Google, plus Sign in with Apple for iOS. Full account deletion inside the app; today's version leaves the login behind.

## R5: v1.3 iOS

- [ ] **K-25 Make iOS shippable**
  - Firebase config, Face ID permission text (missing today), signing, privacy details, Shorebird, TestFlight.
- [ ] **K-26 iOS capture**
  - iOS apps can't read SMS or other apps' notifications directly. Add a Shortcuts action that the user connects to an automation: on a bank notification (iOS 27 or later) or a bank SMS. Also use Gmail and a share-sheet action, and describe the setup honestly in the listing.
  - Publish under an organization Apple Developer account using the D-U-N-S number. Apple expects apps in financial services to come from a legal entity.

## R6: v2.0 family (point 12)

- [ ] **K-27 Households:** invite by link, roles (owner, member, view only), leave and remove.
- [ ] **K-28 Shared budgets:** each expense is private unless shared. Default is private.
- [ ] **K-29 Family view:** who spent what, shared limits and alerts.
  - *Done when:* tests prove a member can't read another member's private expense through the API.

---

## Wave 2: money tools (after v1.1)

None of this is needed for launch. Build one pack per release, in this order, and check K-14 usage before starting the next. Pack A doesn't need sync, so it can come before v1.2.

### Pack A: Bills, subscriptions and debt

- [ ] **K-36 Recurring payments and bills**
  - Rent, utilities, recharges, insurance, SIPs and EMIs on weekly, monthly, quarterly or yearly schedules.
  - Bill calendar, due reminders and mark as paid. A captured payment closes its bill automatically.
  - *Done when:* a captured rent payment marks that month's bill paid and counts once.
- [ ] **K-37 Subscription tracker**
  - Find subscriptions from payment history. Show monthly and yearly totals, next renewal, price increases and free-trial end dates.
  - Read auto-debit pre-alerts. RBI e-mandate rules require them at least 24 hours before the debit, so Kuber can warn "₹649 goes tomorrow". Where they arrive by SMS or email, this needs K-20 or K-21.
  - Explain how to cancel. Kuber can't cancel for the user.
  - *Done when:* a pre-debit alert creates an upcoming item and the real debit closes it.
- [ ] **K-38 Loans and EMIs**
  - Outstanding amount, interest rate, months left and what a prepayment would save.
  - *Done when:* the schedule matches a lender's statement within rounding.
- [ ] **K-39 Credit cards**
  - Billing cycle, statement total, due date reminder and limit used. Store only the last four digits.

### Pack B: Planning and insights

- [ ] **K-40 Safe to spend today**
  - Budget left, minus upcoming bills (K-36), divided by days left. On home and widget.
- [ ] **K-41 Smarter budgets**
  - Roll over unused money, alert at 80% and 100%, and suggest limits from past spending.
- [ ] **K-42 Savings goals**
  - Target, date, monthly amount needed and progress.
- [ ] **K-43 Monthly review**
  - Compare with last month, top payees, total of small payments, unusual or repeated charges, and a share card with amounts hidden by default.
- [ ] **K-44 Find and organize**
  - Search, filters, tags, notes, splitting one payment across categories and receipt photos. Include photos in the K-16 backup.

### Pack C: Investments and net worth

Account Aggregator is closed to us: only entities regulated by a financial sector regulator can receive that data. Track only, with no buy or sell advice, which SEBI regulates.

- [ ] **K-45 Investment tracker**
  - Mutual funds, stocks, FD, RD, PPF, EPF, NPS and gold: amount invested, current value and maturity date. Manual entry first. SIPs link to K-36.
- [ ] **K-46 Statement import and prices**
  - Import the consolidated account statement (CAMS/KFintech or NSDL/CDSL) on the phone. Update mutual fund values from AMFI's daily NAV file when online.
  - Start with mutual funds. Check licence terms before using any stock price feed.
  - *Done when:* importing the same statement twice doesn't duplicate holdings.
- [ ] **K-47 Net worth**
  - Accounts, cash and investments, minus loans and card dues, with a monthly trend.

### Pack D: People, AI and extras

- [ ] **K-48 Split bills and lending**
  - Who owes whom, reminders through the share sheet and settle up. Friends don't need Kuber.
- [ ] **K-49 Trips and events**
  - A separate budget for a trip or wedding, with foreign currency.
- [ ] **K-50 Reports and tax records**
  - PDF and Excel reports by period. A tax records report for rent, insurance, donations and business expenses, with cash payments flagged. Say that it is not tax advice.
- [ ] **K-51 Claude and Cursor access (MCP)**
  - First a local server that reads the K-16 CSV export. Remote access with sign-in comes after K-22.
  - Opt-in. Changes made by AI wait in Review for approval. Keep Gmail-derived expenses out until the K-21 risk is settled.
- [ ] **K-52 Privacy mode**
  - Hide amounts with one tap, in widgets and in the app switcher. Lock with fingerprint or PIN.
- [ ] **K-53 Move from another app**
  - Import CSV from other trackers, with column matching.
- [ ] **K-54 Tamil and Hindi**

---

## Decisions I made for you

Tell me if you disagree with any. The first two are expensive to change later.

| Decision | Choice | Why | Alternative |
| --- | --- | --- | --- |
| Local database | Drift | Maintained, relational, 16 KB ready, good for sync | `isar_community`: less work now, still a small fork |
| Sync | Our own queue and a Worker | Neon can sleep when idle, so cost starts near zero | PowerSync: less code, but about $68/month once live ($49 plus about $19 for an always-on Neon) |
| First release | Android with notification capture, no SMS or sync (agreed) | Automatic capture without the SMS declaration | SMS in v1.0: more coverage, higher review risk |
| Support model | One-time amounts | Matches "no gates" | Yearly supporter plan, later |

## Not now

UPI payments inside Kuber, bank account linking, AI categorization, web app. Revisit after v1.1, using the analytics from K-14.

## Sources

- [Play: SMS permission rules](https://support.google.com/googleplay/android-developer/answer/10208820?hl=en)
- [Play: updating and unpublishing](https://support.google.com/googleplay/android-developer/answer/9859350) and [Android: upload key reset](https://developer.android.com/studio/publish/app-signing)
- [Android: NotificationListenerService](https://developer.android.com/reference/android/service/notification/NotificationListenerService), [Android 15 OTP redaction](https://developer.android.com/about/versions/15/behavior-changes-all), [Play: sensitive permissions](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en), [Play Protect guidance](https://developers.google.com/android/play-protect/warning-dev-guidance)
- [iOS 27 notification trigger in Shortcuts](https://www.reddit.com/r/shortcuts/comments/1wg8g5i/tutorial_how_to_automatically_add_transactions_to/)
- [Android: 16 KB page size](https://developer.android.com/guide/practices/page-sizes)
- [NPCI UPI circular, clause 7.9](https://www.npci.org.in/uploads/UPI_Consolidated_Circular_f9c023a0ef.pdf) and [developer reports of blocked intents](https://www.reddit.com/r/androiddev/comments/1wp68t9/unsigned_upipay_intents_from_a_nonmerchant/)
- [RBI alert changes, The Hindu](https://www.thehindu.com/business/Industry/new-small-digital-transaction-rules-2026-explained-what-do-these-mean/article71841199.ece) and [HDFC and ICICI dates, Indian Express](https://indianexpress.com/article/business/banking-and-finance/banks-stop-sms-alerts-transactions-up-to-rs-500-10995429/)
- [Google: restricted scope verification](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification)
- [Apple review guidelines](https://developer.apple.com/app-store/review/guidelines/): 3.1.1 tips, 3.1.2 subscriptions, 4.8 login, 5.1.1 accounts and legal entity
- [Shorebird FAQ](https://docs.shorebird.dev/code-push/faq/), [PowerSync pricing](https://powersync.com/pricing), [PowerSync with Neon](https://docs.powersync.com/integrations/neon), [Neon pricing](https://neon.com/pricing)
- [FinArt on Play](https://play.google.com/store/apps/details?hl=en_US&id=com.finart)
- [RBI Digital Payments E-mandate Framework, 2026](https://rbi.org.in/Scripts/NotificationUser.aspx?Id=13374&Mode=0)
- [RBI Account Aggregator Directions](https://rbi.org.in/scriptS/BS_ViewMasDirections.aspx?id=12936)
