# CSV export

Open **Settings**, choose **Export to CSV**, and select a date range or leave it on **All dates**. The first and last days are both included. Tap **Save CSV file** and choose a destination in the system file picker. An empty selection shows a message and skips the file picker.

The file contains expenses from every account, including accounts excluded from spending totals, and all income in the selected dates. Income has empty account and category fields. Expense rows display account and category names as they appear in the app, including the parent category for subcategories.

The CSV uses UTF-8 with a byte order mark, comma-separated fields, fixed column names, ISO calendar dates, and decimal amounts with exactly two places. CSV amounts use plain decimal numbers under every display currency setting. Transactions are ordered newest first. Text fields are quoted and embedded quotes are doubled. A leading apostrophe is added to text with formula-like prefixes so it can be imported as text. A spreadsheet editor can remove that marker when it saves a new CSV. [CSV format](https://www.rfc-editor.org/rfc/rfc4180) · [Spreadsheet formula injection](https://owasp.org/www-community/attacks/CSV_Injection)

The file can contain private financial information. The system picker grants access to the selected destination, and Endless Bag only writes the selected file. Exports are limited to 25 MiB. Choose a shorter date range if the file exceeds that limit.
