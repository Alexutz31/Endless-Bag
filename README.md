# Endless Bag

Endless Bag is an on-device expense and income tracker for Android and iOS, built with Flutter. Log income and expenses, organize expenses by account and category, and compare monthly spending with your budget. Expenses, income, accounts, categories, budgets, and recurring schedules are stored locally in SQLite.

[View the public project showcase](https://alexandru-apetroaei-projects.flowingpier16.chatgpt.site/endlessbag/)

## Screenshots

Android captures using sample expenses and budgets. Select an image to open it full size.

<p>
  <a href="docs/screenshots/endlessbag.webp"><img src="docs/screenshots/endlessbag.webp" width="175" alt="Expense history with a sample transaction"></a>
  <a href="docs/screenshots/endlessbag-expense.webp"><img src="docs/screenshots/endlessbag-expense.webp" width="175" alt="Expense entry form with a sample amount and category"></a>
  <a href="docs/screenshots/endlessbag-month.webp"><img src="docs/screenshots/endlessbag-month.webp" width="175" alt="Monthly spending overview with a sample budget and remaining balance"></a>
  <a href="docs/screenshots/endlessbag-recurring.webp"><img src="docs/screenshots/endlessbag-recurring.webp" width="175" alt="Recurring expense setup with a sample monthly bill"></a>
</p>

## What you can do

- **Record expenses.** Enter an amount, choose a category and date, and add an optional note. Edit or delete a saved expense from the history. [Quick expense entry](docs/features/quick-expense-entry.md)
- **Schedule recurring expenses.** Use the repeat icon to create, edit, or stop a weekly, monthly, or yearly schedule. The app records each due occurrence once when it runs. Stopping a schedule keeps its past expenses in history. [Recurring expenses](docs/features/recurring-expenses.md)
- **Record income.** Log money received with an amount, date, and optional note. Open **Income** using the savings icon beside **Add expense** to view, edit, and delete entries and see your income total. Spending and budget progress are calculated from expenses. [Manual income](docs/features/manual-income.md)
- **Customize categories.** Open **Settings → Manage categories** to create and rename categories and subcategories. [Editable categories](docs/features/editable-categories.md)
- **Organize spending by account.** Create and rename accounts, assign expenses to them, and choose which accounts contribute to spending totals and budget progress. Expenses from excluded accounts are still available in history. [Expense accounts](docs/features/expense-accounts.md)
- **Find past expenses.** History shows the newest expenses first. Search notes or exact amounts and combine the search with category, account, and inclusive date-range filters. Use **All categories**, **All accounts**, or **Clear date range** to clear each filter independently. [Expense history](docs/features/expense-history.md)
- **Review this month.** Open **This month** and use the arrows to browse the current month and earlier months. When multiple accounts are included, view them together or select one. Expand a category to see direct spending and subcategory totals. [Monthly spending overview](docs/features/monthly-spending-overview.md)
- **Track budgets.** Set an overall monthly limit and separate limits by category. In the current month’s **All accounts** view, see how much of each budget is left or how far you are over. Limits carry forward each month until you change or clear them. [Category budgets](docs/features/category-budgets.md)
- **Open Settings.** Use the gear icon in the tracker toolbar. [Settings](docs/features/settings.md)

## Run locally

Use a Flutter SDK with Dart 3.8.1 or later in the Dart 3 series. Set up an Android emulator or device, or an iOS simulator with Xcode on macOS. From the repository root, run the following with your device connected or simulator running.

```sh
flutter pub get
flutter run
```

In Android Studio with the Flutter plugin installed, open the repository root, choose your Android device, and run `lib/main.dart`.

## Development

Run `flutter analyze` and `flutter test` from the repository root to check changes.

The app supports English and Romanian. To change user-facing text, edit both ARB files under `lib/l10n/`, run `dart run intl_utils:generate`, and commit the ARB and generated Dart files together. [Flutter localization](docs/features/flutter-localization.md)
