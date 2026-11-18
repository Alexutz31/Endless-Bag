import 'dart:async';

import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';
import 'ledger_style.dart';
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
  late final AppLifecycleListener _lifecycle;
  Timer? _monthRollover;

  @override
  void initState() {
    super.initState();
    _refreshMonth(DateTime.now());
    _lifecycle = AppLifecycleListener(onResume: _updateMonth);
  }

  void _refreshMonth(DateTime now) {
    _monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    _monthRollover?.cancel();
    _monthRollover = Timer(nextMonth.difference(now), _updateMonth);
  }

  void _updateMonth() => setState(() => _refreshMonth(DateTime.now()));

  @override
  void dispose() {
    _monthRollover?.cancel();
    _lifecycle.dispose();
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
    Map<String, String> categoryLabels,
    Map<String, int> categoryTotals,
    ExpenseAmountFormat amountFormat,
  ) {
    return Builder(
      builder: (context) => FutureBuilder<Map<String, int>>(
        future: _categoryBudgets ??= widget.store.loadCategoryBudgets(),
        builder: (context, snapshot) {
          final strings = S.of(context);
          final theme = Theme.of(context);
          final budgets = snapshot.data ?? const <String, int>{};
          final labels = {
            ...categoryLabels,
            for (final category in {...categoryTotals.keys, ...budgets.keys})
              category: categoryLabels[category] ?? category,
          };
          final categories = {...categoryTotals.keys, ...budgets.keys}.toList()
            ..sort((left, right) {
              final bySpending = (categoryTotals[right] ?? 0).compareTo(
                categoryTotals[left] ?? 0,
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
              if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(strings.noMonthlyExpenses),
                ),
              for (final category in categories)
                _CategorySpendingRow(
                  category: category,
                  label: labels[category]!,
                  spent: categoryTotals[category] ?? 0,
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
    final amountFormat = ExpenseAmountFormat(
      Localizations.localeOf(context).toLanguageTag(),
    );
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

          final nextMonth = DateTime(_monthStart.year, _monthStart.month + 1);
          final categoryTotals = <String, int>{};
          var total = 0;
          final ledger = snapshot.requireData;
          final categoryLabels = expenseCategoryLabels(
            strings,
            ledger.options.categories,
          );
          final includedAccounts = {
            for (final account in ledger.options.accounts)
              if (account.includedInTotals) account.id,
          };
          for (final expense in ledger.expenses) {
            if (!includedAccounts.contains(expense.accountId)) continue;
            if (expense.date.isBefore(_monthStart) ||
                !expense.date.isBefore(nextMonth)) {
              continue;
            }
            total += expense.amountInCents;
            categoryTotals.update(
              expense.category,
              (amount) => amount + expense.amountInCents,
              ifAbsent: () => expense.amountInCents,
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  LedgerTotal(
                    label: localizations.formatMonthYear(_monthStart),
                    amount: amountFormat.format(total),
                    caption: strings.monthlySpending,
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<int?>(
                    future: _budget ??= widget.store.loadMonthlyBudget(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return TextButton(
                          onPressed: _reloadBudget,
                          child: Text(strings.budgetLoadError),
                        );
                      }
                      final budget = snapshot.data;
                      final remaining = budget == null ? null : budget - total;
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
                    categoryLabels,
                    categoryTotals,
                    amountFormat,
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
