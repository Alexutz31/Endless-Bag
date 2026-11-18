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

  static String m0(amount) => "${amount} over budget";

  static String m1(amount) => "Limit ${amount}";

  static String m2(amount) => "${amount} remaining";

  static String m3(category) => "Budget for ${category}";

  static String m4(start, end) => "${start} – ${end}";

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
    "addExpense": MessageLookupByLibrary.simpleMessage("Add expense"),
    "allAccounts": MessageLookupByLibrary.simpleMessage("All accounts"),
    "allCategories": MessageLookupByLibrary.simpleMessage("All categories"),
    "allDates": MessageLookupByLibrary.simpleMessage("All dates"),
    "amount": MessageLookupByLibrary.simpleMessage("Amount"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Endless Bag"),
    "budgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load the monthly budget. Retry",
    ),
    "budgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not update the monthly budget. Try again.",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Category"),
    "categoryBills": MessageLookupByLibrary.simpleMessage("Bills"),
    "categoryBudgetExceeded": m0,
    "categoryBudgetLimit": m1,
    "categoryBudgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load category budgets. Retry",
    ),
    "categoryBudgetRemaining": m2,
    "categoryBudgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Could not update the category budget. Try again.",
    ),
    "categoryBudgetTitle": m3,
    "categoryEntertainment": MessageLookupByLibrary.simpleMessage(
      "Entertainment",
    ),
    "categoryFoodAndDrink": MessageLookupByLibrary.simpleMessage(
      "Food & drink",
    ),
    "categoryOther": MessageLookupByLibrary.simpleMessage("Other"),
    "categoryRequired": MessageLookupByLibrary.simpleMessage(
      "Choose a category.",
    ),
    "categoryShopping": MessageLookupByLibrary.simpleMessage("Shopping"),
    "categoryTransport": MessageLookupByLibrary.simpleMessage("Transport"),
    "chooseBudgetCategory": MessageLookupByLibrary.simpleMessage(
      "Choose a category",
    ),
    "clearBudget": MessageLookupByLibrary.simpleMessage("Clear budget"),
    "clearDateRange": MessageLookupByLibrary.simpleMessage("Clear date range"),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "defaultAccount": MessageLookupByLibrary.simpleMessage("Default account"),
    "deleteExpense": MessageLookupByLibrary.simpleMessage("Delete expense"),
    "deleteExpenseMessage": MessageLookupByLibrary.simpleMessage(
      "This expense will be permanently removed.",
    ),
    "deleteExpenseTitle": MessageLookupByLibrary.simpleMessage(
      "Delete expense?",
    ),
    "editAccount": MessageLookupByLibrary.simpleMessage("Edit account"),
    "editExpense": MessageLookupByLibrary.simpleMessage("Edit expense"),
    "editMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Edit monthly budget",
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
    "historyDateRange": m4,
    "includeAccountInTotals": MessageLookupByLibrary.simpleMessage(
      "Include in spending totals",
    ),
    "invalidAmount": MessageLookupByLibrary.simpleMessage(
      "Enter a positive amount with up to two decimal places.",
    ),
    "manageCategoryBudgets": MessageLookupByLibrary.simpleMessage(
      "Manage category budgets",
    ),
    "monthlyBudget": MessageLookupByLibrary.simpleMessage("Monthly budget"),
    "monthlyLimit": MessageLookupByLibrary.simpleMessage("Monthly limit"),
    "monthlyOverview": MessageLookupByLibrary.simpleMessage("Monthly overview"),
    "monthlySpending": MessageLookupByLibrary.simpleMessage("Monthly spending"),
    "noExpenses": MessageLookupByLibrary.simpleMessage("No expenses yet"),
    "noMatchingExpenses": MessageLookupByLibrary.simpleMessage(
      "No expenses match these filters",
    ),
    "noMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "No monthly budget set",
    ),
    "noMonthlyExpenses": MessageLookupByLibrary.simpleMessage(
      "No expenses this month",
    ),
    "optionalNote": MessageLookupByLibrary.simpleMessage("Note (optional)"),
    "overBudget": MessageLookupByLibrary.simpleMessage("Over budget"),
    "remainingBudget": MessageLookupByLibrary.simpleMessage("Remaining budget"),
    "saveAccount": MessageLookupByLibrary.simpleMessage("Save account"),
    "saveBudget": MessageLookupByLibrary.simpleMessage("Save budget"),
    "saveExpense": MessageLookupByLibrary.simpleMessage("Save expense"),
    "saving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "setMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Set monthly budget",
    ),
    "spendingByCategory": MessageLookupByLibrary.simpleMessage(
      "Spending by category",
    ),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This month"),
    "totalSpending": MessageLookupByLibrary.simpleMessage("Total spending"),
  };
}
