# Quick expense entry

1. Tap **Add expense** on the tracker screen.
2. Enter a positive amount in the green amount panel and choose a [category or subcategory](editable-categories.md). The amount field accepts up to 12 digits before the decimal separator and up to two after it. Use a point or comma as the separator.
3. Choose an [account](expense-accounts.md) if multiple accounts exist.
4. Keep today's date or tap **Date** to choose another day. Add a note if needed.
5. Tap **Save expense**. The tracker shows the new expense with its category, amount, account when multiple exist, date, and any note.

Expenses are stored in a local SQLite database and remain available after the app restarts. See [expense history](expense-history.md) for sorting, filtering, and correcting saved entries.

Form text and category labels use [Flutter Intl](flutter-localization.md). Saved category keys and user-entered notes are kept as stored.

If saving fails, the form keeps the entered details so you can retry. If loading fails, tap **Retry** on the tracker screen.
