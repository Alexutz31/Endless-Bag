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

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addExpense": MessageLookupByLibrary.simpleMessage("Add expense"),
    "allCategories": MessageLookupByLibrary.simpleMessage("All categories"),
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
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteExpense": MessageLookupByLibrary.simpleMessage("Delete expense"),
    "deleteExpenseMessage": MessageLookupByLibrary.simpleMessage(
      "This expense will be permanently removed.",
    ),
    "deleteExpenseTitle": MessageLookupByLibrary.simpleMessage(
      "Delete expense?",
    ),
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
    "filterByCategory": MessageLookupByLibrary.simpleMessage(
      "Filter by category",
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
      "No expenses in this category",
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
