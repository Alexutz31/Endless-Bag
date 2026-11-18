import '../generated/l10n.dart';

// Keep the keys unchanged because existing expenses store them in SQLite.
Map<String, String> expenseCategoryLabels(S strings) => {
  'Food & drink': strings.categoryFoodAndDrink,
  'Transport': strings.categoryTransport,
  'Shopping': strings.categoryShopping,
  'Bills': strings.categoryBills,
  'Entertainment': strings.categoryEntertainment,
  'Other': strings.categoryOther,
};
