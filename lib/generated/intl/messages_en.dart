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

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addExpense": MessageLookupByLibrary.simpleMessage("Add expense"),
    "allCategories": MessageLookupByLibrary.simpleMessage("All categories"),
    "amount": MessageLookupByLibrary.simpleMessage("Amount"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Endless Bag"),
    "category": MessageLookupByLibrary.simpleMessage("Category"),
    "categoryBills": MessageLookupByLibrary.simpleMessage("Bills"),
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
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteExpense": MessageLookupByLibrary.simpleMessage("Delete expense"),
    "deleteExpenseMessage": MessageLookupByLibrary.simpleMessage(
      "This expense will be permanently removed.",
    ),
    "deleteExpenseTitle": MessageLookupByLibrary.simpleMessage(
      "Delete expense?",
    ),
    "editExpense": MessageLookupByLibrary.simpleMessage("Edit expense"),
    "expenseActions": MessageLookupByLibrary.simpleMessage("Expense actions"),
    "expenseDate": MessageLookupByLibrary.simpleMessage("Date"),
    "expenseDeleteError": MessageLookupByLibrary.simpleMessage(
      "Could not delete the expense. Try again.",
    ),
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
    "noExpenses": MessageLookupByLibrary.simpleMessage("No expenses yet"),
    "noMatchingExpenses": MessageLookupByLibrary.simpleMessage(
      "No expenses in this category",
    ),
    "optionalNote": MessageLookupByLibrary.simpleMessage("Note (optional)"),
    "saveExpense": MessageLookupByLibrary.simpleMessage("Save expense"),
    "saving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "totalSpending": MessageLookupByLibrary.simpleMessage("Total spending"),
  };
}
