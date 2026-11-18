import '../generated/l10n.dart';
import 'expense_store.dart';

// Keep the keys unchanged because existing expenses store them in SQLite.
Map<String, String> _defaultLabels(S strings) => {
  'Food & drink': strings.categoryFoodAndDrink,
  'Transport': strings.categoryTransport,
  'Shopping': strings.categoryShopping,
  'Bills': strings.categoryBills,
  'Entertainment': strings.categoryEntertainment,
  'Other': strings.categoryOther,
};

Map<String, String> expenseCategoryNames(
  S strings,
  List<ExpenseCategory> categories,
) {
  final defaults = _defaultLabels(strings);
  return {
    for (final category in categories)
      category.id: category.name ?? defaults[category.id] ?? category.id,
  };
}

Map<String, String> expenseCategoryLabels(
  S strings,
  List<ExpenseCategory> categories,
) {
  final names = expenseCategoryNames(strings, categories);
  final groups = expenseCategoryGroups(categories);
  return {
    for (final category in groups[null] ?? const <ExpenseCategory>[]) ...{
      category.id: names[category.id]!,
      for (final child in groups[category.id] ?? const <ExpenseCategory>[])
        child.id: strings.subcategoryPath(
          names[category.id]!,
          names[child.id]!,
        ),
    },
  };
}

Map<String?, List<ExpenseCategory>> expenseCategoryGroups(
  List<ExpenseCategory> categories,
) {
  final groups = <String?, List<ExpenseCategory>>{};
  for (final category in categories) {
    groups.putIfAbsent(category.parentId, () => []).add(category);
  }
  return groups;
}
