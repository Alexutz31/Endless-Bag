// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(parent) => "Add subcategory to ${parent}";

  static String m1(amount) => "${amount} over budget";

  static String m2(amount) => "Limit ${amount}";

  static String m3(amount) => "${amount} remaining";

  static String m4(category) => "Budget for ${category}";

  static String m5(selected, previous) =>
      "Selected month ${selected} · Previous month ${previous}";

  static String m6(name, code) => "${name} (${code})";

  static String m7(start, end) => "${start} – ${end}";

  static String m8(date, time) => "Last manual backup saved ${date} at ${time}";

  static String m9(date) => "Next on ${date}";

  static String m10(parent, child) => "${parent} › ${child}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "accountExcluded": MessageLookupByLibrary.simpleMessage(
      "Excluded from spending totals",
    ),
    "accountIncluded": MessageLookupByLibrary.simpleMessage(
      "Included in spending totals",
    ),
    "accountLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load accounts. Tap to retry.",
    ),
    "accountName": MessageLookupByLibrary.simpleMessage("Account name"),
    "accountNameDuplicate": MessageLookupByLibrary.simpleMessage(
      "Use a different account name.",
    ),
    "accountNameRequired": MessageLookupByLibrary.simpleMessage(
      "Enter an account name",
    ),
    "accountSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save account. Try again.",
    ),
    "accounts": MessageLookupByLibrary.simpleMessage("Accounts"),
    "addAccount": MessageLookupByLibrary.simpleMessage("Add account"),
    "addCategory": MessageLookupByLibrary.simpleMessage("Add category"),
    "addExpense": MessageLookupByLibrary.simpleMessage("Add expense"),
    "addIncome": MessageLookupByLibrary.simpleMessage("Add income"),
    "addRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Add recurring expense",
    ),
    "addSubcategoryTo": m0,
    "allAccounts": MessageLookupByLibrary.simpleMessage("All accounts"),
    "allCategories": MessageLookupByLibrary.simpleMessage("All categories"),
    "allDates": MessageLookupByLibrary.simpleMessage("All dates"),
    "amount": MessageLookupByLibrary.simpleMessage("Amount"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("App language"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Endless Bag"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Backup and restore",
    ),
    "backupDateError": MessageLookupByLibrary.simpleMessage(
      "Could not load the last backup date. Retry",
    ),
    "backupInProgress": MessageLookupByLibrary.simpleMessage(
      "Backup operation in progress",
    ),
    "backupInvalid": MessageLookupByLibrary.simpleMessage(
      "Choose a valid Endless Bag backup file no larger than 25 MiB.",
    ),
    "backupOpenError": MessageLookupByLibrary.simpleMessage(
      "Could not open the file. Check access to its location and try again.",
    ),
    "backupPrivacy": MessageLookupByLibrary.simpleMessage(
      "Backup files contain readable financial data. Choose a private folder or account.",
    ),
    "backupRestoreError": MessageLookupByLibrary.simpleMessage(
      "Could not restore the backup. Your current ledger is still available. Try again.",
    ),
    "backupRestored": MessageLookupByLibrary.simpleMessage("Ledger restored."),
    "backupSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save the backup. Check available storage and try again.",
    ),
    "backupSaved": MessageLookupByLibrary.simpleMessage("Backup file saved."),
    "backupSavedWithoutDate": MessageLookupByLibrary.simpleMessage(
      "Backup file saved. The app could not record the export date.",
    ),
    "backupTooLarge": MessageLookupByLibrary.simpleMessage(
      "This ledger exceeds the 25 MiB backup file limit.",
    ),
    "budgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load the monthly budget. Retry",
    ),
    "budgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not update the monthly budget. Try again.",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Category"),
    "categoryBills": MessageLookupByLibrary.simpleMessage("Bills"),
    "categoryBudgetExceeded": m1,
    "categoryBudgetLimit": m2,
    "categoryBudgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load category budgets. Retry",
    ),
    "categoryBudgetRemaining": m3,
    "categoryBudgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not update the category budget. Try again.",
    ),
    "categoryBudgetTitle": m4,
    "categoryEntertainment": MessageLookupByLibrary.simpleMessage(
      "Entertainment",
    ),
    "categoryFoodAndDrink": MessageLookupByLibrary.simpleMessage(
      "Food & drink",
    ),
    "categoryLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load categories. Tap to retry.",
    ),
    "categoryName": MessageLookupByLibrary.simpleMessage("Category name"),
    "categoryNameDuplicate": MessageLookupByLibrary.simpleMessage(
      "Use a different name in this group.",
    ),
    "categoryNameInvalidSeparator": MessageLookupByLibrary.simpleMessage(
      "Choose a name without the › symbol.",
    ),
    "categoryNameRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a category name",
    ),
    "categoryOther": MessageLookupByLibrary.simpleMessage("Other"),
    "categoryRequired": MessageLookupByLibrary.simpleMessage(
      "Choose a category.",
    ),
    "categorySaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save the category. Try again.",
    ),
    "categoryShopping": MessageLookupByLibrary.simpleMessage("Shopping"),
    "categoryTransport": MessageLookupByLibrary.simpleMessage("Transport"),
    "chooseBudgetCategory": MessageLookupByLibrary.simpleMessage(
      "Choose a category",
    ),
    "clearBudget": MessageLookupByLibrary.simpleMessage("Clear budget"),
    "clearDateRange": MessageLookupByLibrary.simpleMessage("Clear date range"),
    "clearExpenseSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "comparePreviousMonth": MessageLookupByLibrary.simpleMessage(
      "Compare with previous month",
    ),
    "comparisonByCategory": MessageLookupByLibrary.simpleMessage(
      "Spending change by category",
    ),
    "comparisonCategoryAmounts": m5,
    "comparisonExpenses": MessageLookupByLibrary.simpleMessage("Expenses"),
    "comparisonNet": MessageLookupByLibrary.simpleMessage(
      "Income minus expenses",
    ),
    "comparisonSpendingChange": MessageLookupByLibrary.simpleMessage(
      "Spending change",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "confirmStopRecurring": MessageLookupByLibrary.simpleMessage(
      "Stop schedule",
    ),
    "csvExport": MessageLookupByLibrary.simpleMessage("Export to CSV"),
    "csvExportPrivacy": MessageLookupByLibrary.simpleMessage(
      "Save expenses and income to a file you can open in a spreadsheet. Choose a private location for the file.",
    ),
    "csvExportTooLarge": MessageLookupByLibrary.simpleMessage(
      "This export exceeds 25 MiB. Choose a shorter date range.",
    ),
    "csvSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not export the CSV file. Check available storage and try again.",
    ),
    "csvSaved": MessageLookupByLibrary.simpleMessage("CSV file saved."),
    "currencyAustralianDollar": MessageLookupByLibrary.simpleMessage(
      "Australian dollar",
    ),
    "currencyBritishPound": MessageLookupByLibrary.simpleMessage(
      "British pound",
    ),
    "currencyCanadianDollar": MessageLookupByLibrary.simpleMessage(
      "Canadian dollar",
    ),
    "currencyEuro": MessageLookupByLibrary.simpleMessage("Euro"),
    "currencyOption": m6,
    "currencyRomanianLeu": MessageLookupByLibrary.simpleMessage("Romanian leu"),
    "currencySaveError": MessageLookupByLibrary.simpleMessage(
      "Could not change the display currency. Try again.",
    ),
    "currencySwissFranc": MessageLookupByLibrary.simpleMessage("Swiss franc"),
    "currencyUsDollar": MessageLookupByLibrary.simpleMessage("US dollar"),
    "defaultAccount": MessageLookupByLibrary.simpleMessage("Default account"),
    "deleteExpense": MessageLookupByLibrary.simpleMessage("Delete expense"),
    "deleteExpenseMessage": MessageLookupByLibrary.simpleMessage(
      "This expense will be permanently removed.",
    ),
    "deleteExpenseTitle": MessageLookupByLibrary.simpleMessage(
      "Delete expense?",
    ),
    "deleteIncome": MessageLookupByLibrary.simpleMessage("Delete income"),
    "deleteIncomeMessage": MessageLookupByLibrary.simpleMessage(
      "Delete this income entry permanently?",
    ),
    "deviceLanguage": MessageLookupByLibrary.simpleMessage("Device language"),
    "directCategorySpending": MessageLookupByLibrary.simpleMessage(
      "Direct spending",
    ),
    "displayCurrency": MessageLookupByLibrary.simpleMessage("Display currency"),
    "displayCurrencyExplanation": MessageLookupByLibrary.simpleMessage(
      "The currency code appears beside amounts. Stored values stay the same.",
    ),
    "editAccount": MessageLookupByLibrary.simpleMessage("Edit account"),
    "editCategory": MessageLookupByLibrary.simpleMessage("Rename category"),
    "editExpense": MessageLookupByLibrary.simpleMessage("Edit expense"),
    "editIncome": MessageLookupByLibrary.simpleMessage("Edit income"),
    "editMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Edit monthly budget",
    ),
    "editRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Edit recurring expense",
    ),
    "editSubcategory": MessageLookupByLibrary.simpleMessage(
      "Rename subcategory",
    ),
    "expenseActions": MessageLookupByLibrary.simpleMessage("Expense actions"),
    "expenseDate": MessageLookupByLibrary.simpleMessage("Date"),
    "expenseDeleteError": MessageLookupByLibrary.simpleMessage(
      "Could not delete the expense. Try again.",
    ),
    "expenseHistory": MessageLookupByLibrary.simpleMessage("Expense history"),
    "expenseLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load expenses. Retry",
    ),
    "expenseSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save the expense. Try again.",
    ),
    "filterByAccount": MessageLookupByLibrary.simpleMessage(
      "Filter by account",
    ),
    "filterByCategory": MessageLookupByLibrary.simpleMessage(
      "Filter by category",
    ),
    "filterByDateRange": MessageLookupByLibrary.simpleMessage(
      "Filter by date range",
    ),
    "historyDateRange": m7,
    "includeAccountInTotals": MessageLookupByLibrary.simpleMessage(
      "Include in spending totals",
    ),
    "income": MessageLookupByLibrary.simpleMessage("Income"),
    "incomeDeleteError": MessageLookupByLibrary.simpleMessage(
      "Could not delete income. Try again.",
    ),
    "incomeLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load income. Tap to retry.",
    ),
    "incomeSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save income. Try again.",
    ),
    "invalidAmount": MessageLookupByLibrary.simpleMessage(
      "Enter a positive amount with up to two decimal places.",
    ),
    "languageEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "languageRomanian": MessageLookupByLibrary.simpleMessage("Română"),
    "languageSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not change the app language. Try again.",
    ),
    "lastBackupExport": m8,
    "manageCategories": MessageLookupByLibrary.simpleMessage(
      "Manage categories",
    ),
    "manageCategoryBudgets": MessageLookupByLibrary.simpleMessage(
      "Manage category budgets",
    ),
    "monthlyBudget": MessageLookupByLibrary.simpleMessage("Monthly budget"),
    "monthlyComparison": MessageLookupByLibrary.simpleMessage(
      "Month-to-month comparison",
    ),
    "monthlyLimit": MessageLookupByLibrary.simpleMessage("Monthly limit"),
    "monthlyOverview": MessageLookupByLibrary.simpleMessage("Monthly overview"),
    "monthlySpending": MessageLookupByLibrary.simpleMessage("Monthly spending"),
    "nextMonth": MessageLookupByLibrary.simpleMessage("Next month"),
    "noAppPreferences": MessageLookupByLibrary.simpleMessage(
      "No app preferences available yet.",
    ),
    "noBackupExport": MessageLookupByLibrary.simpleMessage(
      "No manual backup saved yet.",
    ),
    "noComparisonExpenses": MessageLookupByLibrary.simpleMessage(
      "No category spending in either month",
    ),
    "noCsvTransactions": MessageLookupByLibrary.simpleMessage(
      "No expenses or income to export for these dates.",
    ),
    "noDisplayCurrency": MessageLookupByLibrary.simpleMessage("No currency"),
    "noExpenses": MessageLookupByLibrary.simpleMessage("No expenses yet"),
    "noIncome": MessageLookupByLibrary.simpleMessage("No income recorded yet"),
    "noMatchingExpenses": MessageLookupByLibrary.simpleMessage(
      "No expenses match these filters",
    ),
    "noMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "No monthly budget set",
    ),
    "noMonthlyExpenses": MessageLookupByLibrary.simpleMessage(
      "No expenses this month",
    ),
    "noRecurringExpenses": MessageLookupByLibrary.simpleMessage(
      "No recurring expenses yet",
    ),
    "optionalNote": MessageLookupByLibrary.simpleMessage("Note (optional)"),
    "overBudget": MessageLookupByLibrary.simpleMessage("Over budget"),
    "previousMonth": MessageLookupByLibrary.simpleMessage("Previous month"),
    "recurringEditsApplyNext": MessageLookupByLibrary.simpleMessage(
      "Changes apply to future occurrences.",
    ),
    "recurringExpenses": MessageLookupByLibrary.simpleMessage(
      "Recurring expenses",
    ),
    "recurringFrequency": MessageLookupByLibrary.simpleMessage("Repeats"),
    "recurringLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load recurring expenses. Tap to retry.",
    ),
    "recurringMonthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "recurringNextOn": m9,
    "recurringSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not save the schedule. Try again.",
    ),
    "recurringStartDate": MessageLookupByLibrary.simpleMessage(
      "First occurrence",
    ),
    "recurringStartInPast": MessageLookupByLibrary.simpleMessage(
      "Choose today or a future date.",
    ),
    "recurringStopError": MessageLookupByLibrary.simpleMessage(
      "Could not stop the schedule. Try again.",
    ),
    "recurringWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "recurringYearly": MessageLookupByLibrary.simpleMessage("Yearly"),
    "remainingBudget": MessageLookupByLibrary.simpleMessage("Remaining budget"),
    "restoreBackupConfirm": MessageLookupByLibrary.simpleMessage(
      "Replace local ledger",
    ),
    "restoreBackupFile": MessageLookupByLibrary.simpleMessage(
      "Restore from backup file",
    ),
    "restoreBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Replace the local ledger?",
    ),
    "restoreBackupWarning": MessageLookupByLibrary.simpleMessage(
      "Restoring replaces all local expenses, income, accounts, categories, budgets, and recurring schedules with the records in this file. Cancel if you want to save a copy of your current ledger first.",
    ),
    "saveAccount": MessageLookupByLibrary.simpleMessage("Save account"),
    "saveBackupFile": MessageLookupByLibrary.simpleMessage("Save backup file"),
    "saveBudget": MessageLookupByLibrary.simpleMessage("Save budget"),
    "saveCategory": MessageLookupByLibrary.simpleMessage("Save category"),
    "saveCsvFile": MessageLookupByLibrary.simpleMessage("Save CSV file"),
    "saveExpense": MessageLookupByLibrary.simpleMessage("Save expense"),
    "saveIncome": MessageLookupByLibrary.simpleMessage("Save income"),
    "saveRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Save schedule",
    ),
    "saving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "searchExpenseHistory": MessageLookupByLibrary.simpleMessage(
      "Search by note or amount",
    ),
    "setMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Set monthly budget",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "spendingByCategory": MessageLookupByLibrary.simpleMessage(
      "Spending by category",
    ),
    "stopRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Stop recurring expense",
    ),
    "stopRecurringMessage": MessageLookupByLibrary.simpleMessage(
      "Stop future occurrences? Expenses already recorded will remain in history.",
    ),
    "subcategoryPath": m10,
    "systemBackupStatus": MessageLookupByLibrary.simpleMessage(
      "Manage automatic backup and its status in your device settings.",
    ),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This month"),
    "totalIncome": MessageLookupByLibrary.simpleMessage("Total income"),
    "totalSpending": MessageLookupByLibrary.simpleMessage("Total spending"),
  };
}
