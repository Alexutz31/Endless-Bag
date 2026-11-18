# Recurring expenses

Open **Recurring expenses** using the repeat icon on the tracker, then choose **Add recurring expense**. Enter a positive amount, select a category and account as needed, and choose a weekly, monthly, or yearly schedule. Choose today or a future date for the **First occurrence**. Notes are optional.

Weekly schedules keep the selected weekday. Monthly and yearly schedules use the original day when possible and the last day of shorter months. For example, a monthly schedule starting January 31 runs February 28 or 29 and returns to March 31.

The app records all due occurrences as regular expenses when it loads history, the monthly overview, or schedules. It refreshes the history, overview, and schedule list when the app resumes or the date rolls over while the app is open. Each due expense is recorded once and follows normal account inclusion, history, and budget rules. Deleting a generated expense permanently removes that entry.

Tap a schedule to edit its amount, category, account, frequency, or note. Changes apply from the next occurrence. Changing frequency uses the next scheduled date as the starting point for the new frequency. To choose a different first date, stop the schedule and create a new one. Use **Stop recurring expense** to stop future occurrences. Previously recorded expenses stay in history.

Schedules and generated expenses are stored on-device in SQLite. The app records each expense and advances its schedule in the same transaction, so reopening, retrying, or deleting a history entry does not recreate an occurrence. Scheduled expenses are recorded when the app runs.
