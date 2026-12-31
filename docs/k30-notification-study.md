# K-30: Which payments produce a notification

This study finds out, for each bank and UPI app, whether outgoing payments produce a notification,
whether the text includes the amount and payee, and whether Android hides the content.
The results set the capture target for v1.0, and anonymized samples become the parser tests for K-18.

## Build and install

The logger exists only in the dev flavor (`com.skndan.kuber.dev`, shown as KuberDev).

```sh
flutter build apk -t lib/main_dev.dart --flavor dev --dart-define-from-file=env/dev.json --debug
adb install -r build/app/outputs/flutter-apk/app-dev-debug.apk
```

Install over adb. In India, Play Protect blocks APKs with notification access when they are installed
from a browser or chat app.

## Set up

1. Open KuberDev and tap the bug button on the left edge of the screen.
2. Open **Apps to record** and switch off the apps you don't use.
3. Tap **Settings** and allow notification access for KuberDev. Back in the app, the status should read
   "Notification access is on".
4. In Android's battery settings for KuberDev, allow background activity or choose "Unrestricted".
5. Make sure notifications are turned on in each bank, UPI and email app you are testing.

If a tester's bank app is missing from the list, add its package name to
`android/app/src/dev/kotlin/com/skndan/kuber/NotificationFilter.kt` and rebuild.

## Make payments

Each tester uses the apps they normally pay with and makes:

- at least two outgoing payments of ₹500 or less per app
- at least one outgoing payment above ₹500 per app

Swipe KuberDev away before paying, so the test shows whether capture works while the app is closed.
Across testers, include at least one bank that sends email alerts.

## Compare with UPI history

1. Open the bug button and tap **Refresh**.
2. For each payment in the UPI or bank history, look for a log entry with a matching time and amount.
3. Check whether the entry includes the amount and the payee.
4. Entries marked `[Hidden by Android]` arrived with their content hidden or empty.
5. If the phone showed a notification that is missing from the log, write that in the notes.
   This matters most for email: the logger keeps an email only when the sender looks like a bank
   and the preview mentions a payment. Messages that look like one-time passwords are never recorded.

## Finish

1. Tap **Export** and send the file to Balaji, or keep it and fill in the table yourself.
2. Tap **Clear** and confirm.
3. Uninstall KuberDev.

## Findings

Add one row per app and phone.

| App | Phone and Android version | Payments of ₹500 or less notified (x of y) | Payments above ₹500 notified (x of y) | Amount present | Payee present | Android hid content | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |

## Anonymize samples

Raw exports contain personal financial data. Keep them out of git. Files named `notification_probe*.jsonl`
are git-ignored, but a renamed export is not.

Before a sample goes into the repo, replace:

| Data | Replacement |
| --- | --- |
| Names of people and merchants | `PAYEE NAME` |
| UPI IDs | `payee@bank` |
| Account and card digits | `XX1234` |
| Reference and transaction numbers | Dummy digits of the same length |
| Balances | A dummy amount in the same format |

Keep the wording, punctuation and number format unchanged, because the parser depends on them.
Read each sample once more for phone numbers or email addresses.

Save anonymized samples in `test/fixtures/notifications/`, then delete the raw exports.
