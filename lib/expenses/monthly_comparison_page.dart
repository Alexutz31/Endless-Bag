import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../settings/currency_preferences.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';
import 'ledger_style.dart';
import 'monthly_spending.dart';

class MonthlyComparisonPage extends StatefulWidget {
  const MonthlyComparisonPage({
    super.key,
    required this.store,
    required this.selected,
    required this.previous,
    required this.categories,
    required this.account,
  });

  final ExpenseStore store;
  final MonthlySpending selected;
  final MonthlySpending previous;
  final List<ExpenseCategory> categories;
  final ExpenseAccount? account;

  @override
  State<MonthlyComparisonPage> createState() => _MonthlyComparisonPageState();
}

class _MonthlyComparisonPageState extends State<MonthlyComparisonPage> {
  late Future<List<IncomeEntry>>? _income = widget.account == null
      ? widget.store.loadIncome()
      : null;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final format = CurrencyDisplay.formatOf(context);
    final theme = Theme.of(context);
    final account = widget.account;
    final selected = widget.selected;
    final previous = widget.previous;
    final names = expenseCategoryNames(strings, widget.categories);
    String label(String id) => names[id] ?? id;
    final parents = {
      for (final category in widget.categories) category.id: category.parentId,
    };
    final selectedGroups = selected.groups(parents);
    final previousGroups = previous.groups(parents);
    final categoryIds = {
      ...selectedGroups.totals.keys,
      ...previousGroups.totals.keys,
    }.toList()..sort((a, b) => label(a).compareTo(label(b)));

    Widget categoryRow(String title, int selected, int previous) =>
        _CategoryComparisonRow(
          title: title,
          selected: selected,
          previous: previous,
          format: format,
        );

    return Scaffold(
      appBar: AppBar(title: Text(strings.monthlyComparison)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FutureBuilder<List<IncomeEntry>>(
              future: _income,
              builder: (context, snapshot) {
                final income = snapshot.data;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      account == null
                          ? strings.allAccounts
                          : account.name ?? strings.defaultAccount,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    LedgerTotal(
                      label: strings.comparisonSpendingChange,
                      amount: format.format(
                        selected.total - previous.total,
                        showPlus: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      LinearProgressIndicator(semanticsLabel: strings.income),
                    if (snapshot.hasError)
                      TextButton(
                        onPressed: () => setState(() {
                          _income = widget.store.loadIncome();
                        }),
                        child: Text(strings.incomeLoadError),
                      ),
                    for (final month in [selected, previous])
                      _MonthAmounts(
                        heading: localizations.formatMonthYear(month.month),
                        expenses: month.total,
                        income: income == null
                            ? null
                            : month.totalIncome(income),
                        format: format,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      strings.comparisonByCategory,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (categoryIds.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(strings.noComparisonExpenses),
                      ),
                    for (final category in categoryIds)
                      _CategoryComparisonGroup(
                        root: category,
                        selected: selected,
                        previous: previous,
                        selectedGroups: selectedGroups,
                        previousGroups: previousGroups,
                        label: label,
                        row: categoryRow,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthAmounts extends StatelessWidget {
  const _MonthAmounts({
    required this.heading,
    required this.expenses,
    required this.income,
    required this.format,
  });

  final String heading;
  final int expenses;
  final int? income;
  final ExpenseAmountFormat format;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final income = this.income;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(heading, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (income != null)
              LedgerRowTitle(
                label: strings.income,
                amount: format.format(income),
              ),
            LedgerRowTitle(
              label: strings.comparisonExpenses,
              amount: format.format(expenses),
            ),
            if (income != null)
              LedgerRowTitle(
                label: strings.comparisonNet,
                amount: format.format(income - expenses),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryComparisonGroup extends StatelessWidget {
  const _CategoryComparisonGroup({
    required this.root,
    required this.selected,
    required this.previous,
    required this.selectedGroups,
    required this.previousGroups,
    required this.label,
    required this.row,
  });

  final String root;
  final MonthlySpending selected;
  final MonthlySpending previous;
  final MonthlyCategoryGroups selectedGroups;
  final MonthlyCategoryGroups previousGroups;
  final String Function(String) label;
  final Widget Function(String, int, int) row;

  @override
  Widget build(BuildContext context) {
    final children = {
      ...?selectedGroups.children[root],
      ...?previousGroups.children[root],
    }.toList()..sort((a, b) => label(a).compareTo(label(b)));
    final title = row(
      label(root),
      selectedGroups.totals[root] ?? 0,
      previousGroups.totals[root] ?? 0,
    );
    if (children.isEmpty) return title;
    return ExpansionTile(
      key: PageStorageKey(root),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsetsDirectional.only(start: 20),
      title: title,
      children: [
        if (selected.categoryTotals.containsKey(root) ||
            previous.categoryTotals.containsKey(root))
          row(
            S.of(context).directCategorySpending,
            selected.categoryTotals[root] ?? 0,
            previous.categoryTotals[root] ?? 0,
          ),
        for (final child in children)
          row(
            label(child),
            selected.categoryTotals[child] ?? 0,
            previous.categoryTotals[child] ?? 0,
          ),
      ],
    );
  }
}

class _CategoryComparisonRow extends StatelessWidget {
  const _CategoryComparisonRow({
    required this.title,
    required this.selected,
    required this.previous,
    required this.format,
  });

  final String title;
  final int selected;
  final int previous;
  final ExpenseAmountFormat format;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LedgerRowTitle(
          label: title,
          amount: format.format(selected - previous, showPlus: true),
        ),
        Text(
          S
              .of(context)
              .comparisonCategoryAmounts(
                format.format(selected),
                format.format(previous),
              ),
        ),
      ],
    ),
  );
}
