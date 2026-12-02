# Backup and restore

From the tracker, open **Settings**. Use **Save backup file** and choose a private location in the system file picker. An available provider can include Google Drive on Android, iCloud Drive on iOS, or local storage. Settings shows the date and time of the last successful manual export when available.

To recover your records, choose **Restore from backup file**, select an Endless Bag backup, and review the confirmation. Restoring replaces the local ledger in one transaction. Save your current ledger first if you want to keep a copy. Canceling or failing to restore leaves the existing ledger in place.

## Data and access

The versioned backup includes expenses, income, accounts, categories, monthly and category budgets, and recurring schedules with their next-occurrence progress. It preserves IDs, notes, amounts in cents, and dates. The app rejects invalid, unsupported, or oversized backups before showing confirmation. Manual backup files have a 25 MiB limit. Manual restore preserves local preferences such as app language and display currency.

The export contains readable financial data. Keep it in a private folder or account and share it only with people you trust. The system picker grants access to the chosen document. Endless Bag requires no storage permission or app account. It does not host backups or access other files in the chosen account.

## System backup and costs

Android Auto Backup is limited to 25 MB per app per user. Endless Bag opts in for its database and requires Android's encryption capability for cloud backup. On Android 8.1 and earlier, use a manual backup. Android 12 and later can also transfer the database directly between devices. The OS controls when it backs up and restores. [Android Auto Backup](https://developer.android.com/identity/data/autobackup)

On iOS, the ledger stays in the app sandbox and is eligible for device iCloud Backup when enabled. Apple controls when the backup runs and restores it as part of device recovery. iCloud Backup and iCloud Drive share the account storage allowance, which starts at 5 GB. [What iCloud backs up](https://support.apple.com/en-us/108770) · [iCloud storage](https://support.apple.com/en-us/108922)

Endless Bag has no backend, service credentials, or per-backup operating cost. Android Auto Backup carries no separate storage charge. Manual copies use the user's destination quota. A standard Google Account includes up to 15 GB shared across its services. iCloud backups use the user's iCloud plan. [Google storage](https://support.google.com/accounts/answer/9312312) Settings reports manual export completion. System backup status is managed in the device settings.
