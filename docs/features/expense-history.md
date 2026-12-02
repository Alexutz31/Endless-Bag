# Expense history

The tracker shows total spending in a green summary panel above the history.
Each entry has a category icon and a labeled category. Tap the **Add expense**
button at the bottom to create an entry or **This month** to open the month view.

The tracker shows saved expenses by expense date, newest first. Expenses with
the same date appear in reverse order of entry. **Total spending** includes expenses from [included accounts](expense-accounts.md), even when the list is filtered.
Tap **This month** for a [monthly spending overview](monthly-spending-overview.md).

- Use **Filter by category** to narrow the list. Choose **All categories** to
  clear the filter. Selecting a parent category includes its subcategories.
  Select a [subcategory](editable-categories.md) to see only its expenses.
- Use **Filter by account** when multiple accounts exist. The list can show expenses from any account, including excluded accounts. Choose **All accounts** to clear this filter.
- Use **Filter by date range** to choose the first and last dates. Both dates count. Select **Clear date range** on the filter row to show all dates again.
- Search and the category, account, and date range filters apply together. History shows a message when no expenses match. Filter selections are kept while the app is open. [Search expense history](expense-history-search.md)
- Tap an expense or choose **Edit expense** from its actions menu to change the
  amount, category, account, date, or note. Tap **Save expense** to apply the changes.
- Choose **Delete expense** from the actions menu and confirm **Delete** to
  permanently remove the record. Choose **Cancel** to keep it.

[Recurring expenses](recurring-expenses.md) appear as regular expenses on their scheduled dates. Edit or delete an occurrence from history. Manage future occurrences from the recurring expenses screen.

Edits and deletions update the local SQLite database. The tracker refreshes the
history and total after either change. If an operation fails, the app shows an
error and lets you try again.
