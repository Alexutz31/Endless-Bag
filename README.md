# Endless Bag

Endless Bag is a Flutter app for recording expenses, organizing them by account, and tracking monthly spending against a budget. Enter expenses and income manually as you go. The app stores your expenses, income, accounts, and budgets on your device in SQLite.

## What you can do

- **Record expenses.** Enter an amount, choose a category and date, and add an optional note. Edit or delete a saved expense from the history. [Quick expense entry](docs/features/quick-expense-entry.md)
- **Schedule recurring expenses.** Record weekly, monthly, or yearly expenses as they come due. Edit or stop a schedule from the recurring expenses screen. [Recurring expenses](docs/features/recurring-expenses.md)
- **Record income.** Log money received with an amount, date, and optional note. View, edit, and delete entries from the separate income list. [Manual income](docs/features/manual-income.md)
- **Customize categories.** Create and rename categories and subcategories, then assign each expense where it belongs. [Editable categories](docs/features/editable-categories.md)
- **Organize spending by account.** Create and rename accounts, assign expenses to them, and choose which accounts contribute to spending totals and budget progress. Expenses from excluded accounts are still available in history. [Expense accounts](docs/features/expense-accounts.md)
- **Find past expenses.** History shows the newest expenses first. Combine category, account, and inclusive date-range filters. Use **All categories**, **All accounts**, or **Clear date range** to clear each filter independently. [Expense history](docs/features/expense-history.md)
- **Review this month.** Open **This month** to browse monthly spending across included accounts or for one account. Expand a category to see direct spending and subcategory totals. [Monthly spending overview](docs/features/monthly-spending-overview.md)
- **Track budgets.** Set an overall monthly limit and separate limits by category. The overview shows how much of each budget is left or how far you are over. Limits carry forward each month until you change or clear them. [Category budgets](docs/features/category-budgets.md)

## Run locally

Use a Flutter SDK with Dart 3.8.1 or newer. Set up an Android emulator or device, or an iOS simulator with Xcode on macOS. From the repository root, run the following with your device connected or simulator running.

```sh
flutter pub get
flutter run
```

In Android Studio with the Flutter plugin installed, open the repository root, choose your Android device, and run `lib/main.dart`.

## Development

Run `flutter analyze` and `flutter test` from the repository root to check changes.

English is the current app language. To change user-facing text, edit the ARB file under `lib/l10n/`, run `dart run intl_utils:generate`, and commit the ARB and generated Dart files together. [Flutter localization](docs/features/flutter-localization.md)
