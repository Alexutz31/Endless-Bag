import 'expense_store.dart';

typedef MonthlyCategoryGroups = ({
  Map<String, int> totals,
  Map<String, List<String>> children,
});

class MonthlySpending {
  const MonthlySpending(this.month, this.total, this.categoryTotals);

  final DateTime month;
  final int total;
  final Map<String, int> categoryTotals;

  factory MonthlySpending.calculate(
    DateTime month,
    Iterable<Expense> expenses,
    Set<int> accountIds,
  ) {
    var total = 0;
    final categoryTotals = <String, int>{};
    for (final expense in expenses) {
      if (!accountIds.contains(expense.accountId) ||
          !_inMonth(expense.date, month)) {
        continue;
      }
      total += expense.amountInCents;
      categoryTotals.update(
        expense.category,
        (amount) => amount + expense.amountInCents,
        ifAbsent: () => expense.amountInCents,
      );
    }
    return MonthlySpending(month, total, categoryTotals);
  }

  MonthlyCategoryGroups groups(
    Map<String, String?> parents, {
    Iterable<String> extraCategories = const [],
  }) {
    final totals = <String, int>{};
    final children = <String, List<String>>{};
    for (final category in {...categoryTotals.keys, ...extraCategories}) {
      final parent = parents[category];
      final root = parent ?? category;
      final spent = categoryTotals[category] ?? 0;
      totals.update(root, (total) => total + spent, ifAbsent: () => spent);
      if (parent != null) {
        children.putIfAbsent(parent, () => []).add(category);
      }
    }
    return (totals: totals, children: children);
  }

  int totalIncome(Iterable<IncomeEntry> entries) {
    return entries.fold(
      0,
      (total, entry) =>
          _inMonth(entry.date, month) ? total + entry.amountInCents : total,
    );
  }
}

// Use the parsed calendar date shown in history, including for restored data.
bool _inMonth(DateTime date, DateTime month) =>
    date.year == month.year && date.month == month.month;
