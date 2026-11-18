# Expense accounts

Open **Accounts** from the wallet icon on the history screen. Use **Add account** to create an account, or tap an existing account to rename it or change whether it contributes to spending totals. Use a distinct name for each account. Names are required and surrounding whitespace is trimmed.

When recording or editing an expense, use the **Account** selector if multiple accounts exist. A new expense uses the selected history account or the default account when history shows all accounts. History can filter by account and category together. It includes expenses from excluded accounts, and each row shows its account when multiple accounts exist.

The history spending total, monthly overview, and monthly and category budget progress use only included accounts. Changing inclusion applies to existing and future expenses in that account. History filters apply to the list. Use the [monthly overview](monthly-spending-overview.md) account filter to inspect spending from a single included account.

Accounts and expense assignments live in the on-device SQLite database. Upgrading assigns existing expenses to the default account, which starts included. Renaming an account preserves assignments through its stable ID. Accounts can be created and edited.
