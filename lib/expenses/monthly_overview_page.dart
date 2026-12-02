import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../settings/currency_preferences.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';
import 'ledger_style.dart';
import 'local_day_refresh.dart';
import 'monthly_comparison_page.dart';
import 'monthly_spending.dart';
import 'spending_limit_dialog.dart';

class MonthlyOverviewPage extends StatefulWidget {
  const MonthlyOverviewPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<MonthlyOverviewPage> createState() => _MonthlyOverviewPageState();
}

class _MonthlyOverviewPageState extends State<MonthlyOverviewPage> {
  Future<ExpenseLedger>? _expenses;
  Future<int?>? _budget;
  Future<Map<String, int>>? _categoryBudgets;
  late DateTime _monthStart;
  DateTime? _selectedMonth;
  int? _accountId;
  late final LocalDayRefresh _dayRefresh;

  @override
  void initState() {
    super.initState();
    _refreshMonth(DateTime.now());
    _dayRefresh = LocalDayRefresh(_updateMonth);
  }

  void _refreshMonth(DateTime now) {
    _monthStart = DateTime(now.year, now.month);
    final selection = _selectedMonth;
    if (selection != null && !selection.isBefore(_monthStart)) {
      _selectedMonth = null;
    }
  }

  void _updateMonth() {
    setState(() {
      _expenses = null;
      _refreshMonth(DateTime.now());
    });
  }

  void _moveMonth(int offset) {
    final month = _selectedMonth ?? _monthStart;
    final target = DateTime(month.year, month.month + offset);
    setState(() {
      _selectedMonth = target.isBefore(_monthStart) ? target : null;
    });
  }

  @override
  void dispose() {
    _dayRefresh.dispose();
    super.dispose();
  }

  void _reloadExpenses() {
    setState(() {
      _expenses = null;
    });
  }

  void _reloadBudget() {
    setState(() {
      _budget = null;
    });
  }

  Future<void> _editBudget(int? currentBudget) async {
    final strings = S.of(context);
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SpendingLimitDialog(
        title: currentBudget == null
            ? strings.setMonthlyBudget
            : strings.editMonthlyBudget,
        saveError: strings.budgetSaveError,
        currentBudget: currentBudget,
        save: widget.store.saveMonthlyBudget,
      ),
    );
    if (mounted && changed == true) _reloadBudget();
  }

  void _reloadCategoryBudgets() {
    setState(() {
      _categoryBudgets = null;
    });
  }

  Future<void> _manageCategoryBudgets(
    Map<String, String> labels,
    Map<String, int> budgets,
  ) async {
    final strings = S.of(context);
    final category = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(strings.chooseBudgetCategory),
        children: [
          for (final option in labels.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, option.key),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(option.value),
              ),
            ),
        ],
      ),
    );
    if (category == null || !mounted) return;
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SpendingLimitDialog(
        title: strings.categoryBudgetTitle(labels[category]!),
        saveError: strings.categoryBudgetSaveError,
        currentBudget: budgets[category],
        save: (amount) => widget.store.saveCategoryBudget(category, amount),
      ),
    );
    if (mounted && changed == true) _reloadCategoryBudgets();
  }

  Widget _categoryBreakdown(
    List<ExpenseCategory> definitions,
    MonthlySpending spending,
    ExpenseAmountFormat amountFormat, {
    required bool showBudgets,
  }) {
    return Builder(
      builder: (context) => FutureBuilder<Map<String, int>>(
        future: showBudgets
            ? (_categoryBudgets ??= widget.store.loadCategoryBudgets())
            : null,
        builder: (context, snapshot) {
          final strings = S.of(context);
          final theme = Theme.of(context);
          final budgets = showBudgets
              ? snapshot.data ?? const <String, int>{}
              : const <String, int>{};
          final categoryTotals = spending.categoryTotals;
          final categoryLabels = expenseCategoryLabels(strings, definitions);
          final names = expenseCategoryNames(strings, definitions);
          final parents = {
            for (final category in definitions) category.id: category.parentId,
          };
          final labels = {
            ...categoryLabels,
            for (final category in {...categoryTotals.keys, ...budgets.keys})
              category: categoryLabels[category] ?? category,
          };
          final (totals: groupedTotals, :children) = spending.groups(
            parents,
            extraCategories: budgets.keys,
          );
          final categories = groupedTotals.keys.toList()
            ..sort((left, right) {
              final bySpending = groupedTotals[right]!.compareTo(
                groupedTotals[left]!,
              );
              return bySpending != 0
                  ? bySpending
                  : labels[left]!.compareTo(labels[right]!);
            });
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.spendingByCategory,
                style: theme.textTheme.titleMedium,
              ),
              if (showBudgets) ...[
                if (snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator()
                else if (snapshot.hasError)
                  TextButton(
                    onPressed: _reloadCategoryBudgets,
                    child: Text(strings.categoryBudgetLoadError),
                  )
                else
                  TextButton(
                    onPressed: () => _manageCategoryBudgets(labels, budgets),
                    child: Text(strings.manageCategoryBudgets),
                  ),
              ],
              if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(strings.noMonthlyExpenses),
                ),
              for (final category in categories)
                if (children[category] case final subcategories?)
                  ExpansionTile(
                    key: PageStorageKey<String>(category),
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsetsDirectional.only(
                      start: 20,
                    ),
                    leading: LedgerBadge.category(category),
                    title: LedgerRowTitle(
                      label: labels[category]!,
                      amount: amountFormat.format(groupedTotals[category]!),
                    ),
                    children: [
                      _CategorySpendingRow(
                        category: category,
                        label: strings.directCategorySpending,
                        spent: categoryTotals[category] ?? 0,
                        budget: budgets[category],
                        amountFormat: amountFormat,
                      ),
                      for (final child in subcategories)
                        _CategorySpendingRow(
                          category: child,
                          label: names[child]!,
                          spent: categoryTotals[child] ?? 0,
                          budget: budgets[child],
                          amountFormat: amountFormat,
                        ),
                    ],
                  )
                else
                  _CategorySpendingRow(
                    category: category,
                    label: labels[category]!,
                    spent: groupedTotals[category]!,
                    budget: budgets[category],
                    amountFormat: amountFormat,
                  ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final amountFormat = CurrencyDisplay.formatOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.monthlyOverview)),
      body: FutureBuilder<ExpenseLedger>(
        future: _expenses ??= widget.store.loadLedger(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reloadExpenses,
                child: Text(strings.expenseLoadError),
              ),
            );
          }

          final month = _selectedMonth ?? _monthStart;
          final showBudgets = _selectedMonth == null && _accountId == null;
          final ledger = snapshot.requireData;
          final includedAccounts = {
            for (final account in ledger.options.accounts)
              if (account.includedInTotals) account.id: account,
          };
          final scope = {
            for (final id in includedAccounts.keys)
              if (_accountId == null || _accountId == id) id,
          };
          final spending = MonthlySpending.calculate(
            month,
            ledger.expenses,
            scope,
          );
          final total = spending.total;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: strings.previousMonth,
                        onPressed: month.isAfter(DateTime(1900))
                            ? () => _moveMonth(-1)
                            : null,
                        icon: const BackButtonIcon(),
                      ),
                      Flexible(
                        child: Text(
                          localizations.formatMonthYear(month),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        tooltip: strings.nextMonth,
                        onPressed: month.isBefore(_monthStart)
                            ? () => _moveMonth(1)
                            : null,
                        icon: const Icon(Icons.navigate_next),
                      ),
                    ],
                  ),
                  if (includedAccounts.length > 1) ...[
                    DropdownButtonFormField<int>(
                      value: _accountId ?? 0,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.filterByAccount,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(strings.allAccounts),
                        ),
                        for (final account in includedAccounts.values)
                          DropdownMenuItem(
                            value: account.id,
                            child: Text(account.name ?? strings.defaultAccount),
                          ),
                      ],
                      onChanged: (id) =>
                          setState(() => _accountId = id == 0 ? null : id),
                    ),
                    const SizedBox(height: 12),
                  ],
                  LedgerTotal(
                    label: strings.monthlySpending,
                    amount: amountFormat.format(total),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () {
                        final previous = MonthlySpending.calculate(
                          DateTime(month.year, month.month - 1),
                          ledger.expenses,
                          scope,
                        );
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => MonthlyComparisonPage(
                              store: widget.store,
                              selected: spending,
                              previous: previous,
                              categories: ledger.options.categories,
                              account: includedAccounts[_accountId],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.compare_arrows),
                      label: Text(strings.comparePreviousMonth),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (showBudgets)
                    FutureBuilder<int?>(
                      future: _budget ??= widget.store.loadMonthlyBudget(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          return TextButton(
                            onPressed: _reloadBudget,
                            child: Text(strings.budgetLoadError),
                          );
                        }
                        final budget = snapshot.data;
                        final remaining = budget == null
                            ? null
                            : budget - total;
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.monthlyBudget,
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (budget == null)
                                  Text(strings.noMonthlyBudget)
                                else ...[
                                  Text(amountFormat.format(budget)),
                                  const SizedBox(height: 8),
                                  Text(
                                    remaining! < 0
                                        ? strings.overBudget
                                        : strings.remainingBudget,
                                  ),
                                  Text(
                                    amountFormat.format(remaining.abs()),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: remaining < 0
                                          ? theme.colorScheme.error
                                          : null,
                                    ),
                                  ),
                                  if (budget > 0) ...[
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: (total / budget).clamp(0.0, 1.0),
                                        minHeight: 6,
                                        color: remaining < 0
                                            ? theme.colorScheme.error
                                            : null,
                                        semanticsLabel: strings.monthlyBudget,
                                      ),
                                    ),
                                  ],
                                ],
                                TextButton(
                                  onPressed: () => _editBudget(budget),
                                  child: Text(
                                    budget == null
                                        ? strings.setMonthlyBudget
                                        : strings.editMonthlyBudget,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 20),
                  _categoryBreakdown(
                    ledger.options.categories,
                    spending,
                    amountFormat,
                    showBudgets: showBudgets,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategorySpendingRow extends StatelessWidget {
  const _CategorySpendingRow({
    required this.category,
    required this.label,
    required this.spent,
    required this.budget,
    required this.amountFormat,
  });

  final String category;
  final String label;
  final int spent;
  final int? budget;
  final ExpenseAmountFormat amountFormat;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final limit = budget;
    final remaining = limit == null ? 0 : limit - spent;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: LedgerBadge.category(category),
      title: LedgerRowTitle(label: label, amount: amountFormat.format(spent)),
      subtitle: limit == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.categoryBudgetLimit(amountFormat.format(limit))),
                Text(
                  remaining < 0
                      ? strings.categoryBudgetExceeded(
                          amountFormat.format(-remaining),
                        )
                      : strings.categoryBudgetRemaining(
                          amountFormat.format(remaining),
                        ),
                ),
              ],
            ),
    );
  }
}
