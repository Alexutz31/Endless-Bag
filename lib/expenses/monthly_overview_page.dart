import 'dart:async';

import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';

class MonthlyOverviewPage extends StatefulWidget {
  const MonthlyOverviewPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<MonthlyOverviewPage> createState() => _MonthlyOverviewPageState();
}

class _MonthlyOverviewPageState extends State<MonthlyOverviewPage> {
  Future<List<Expense>>? _expenses;
  Future<int?>? _budget;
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
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BudgetDialog(
        currentBudget: currentBudget,
        save: widget.store.saveMonthlyBudget,
      ),
    );
    if (mounted && changed == true) _reloadBudget();
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final amountFormat = ExpenseAmountFormat(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final categoryLabels = expenseCategoryLabels(strings);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.monthlyOverview)),
      body: FutureBuilder<List<Expense>>(
        future: _expenses ??= widget.store.load(),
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
          for (final expense in snapshot.requireData) {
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
          final categories = categoryTotals.entries.toList()
            ..sort((left, right) => right.value.compareTo(left.value));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.formatMonthYear(_monthStart)),
                      const SizedBox(height: 8),
                      Text(strings.monthlySpending),
                      Text(
                        amountFormat.format(total),
                        style: theme.textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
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
              Text(
                strings.spendingByCategory,
                style: theme.textTheme.titleMedium,
              ),
              if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(strings.noMonthlyExpenses),
                ),
              for (final category in categories)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(categoryLabels[category.key] ?? category.key),
                  trailing: Text(amountFormat.format(category.value)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.currentBudget, required this.save});

  final int? currentBudget;
  final Future<void> Function(int?) save;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    final budget = widget.currentBudget;
    _amount = TextEditingController(
      text: budget == null ? null : ExpenseAmountFormat('en').format(budget),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(int? amountInCents) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.save(amountInCents);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.currentBudget == null
              ? strings.setMonthlyBudget
              : strings.editMonthlyBudget,
        ),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                autofocus: true,
                enabled: !_saving,
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: strings.monthlyLimit),
                validator: (value) => parsePositiveAmount(value ?? '') == null
                    ? strings.invalidAmount
                    : null,
              ),
              if (_saveFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    strings.budgetSaveError,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          if (widget.currentBudget != null)
            TextButton(
              onPressed: _saving ? null : () => _save(null),
              child: Text(strings.clearBudget),
            ),
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _saving
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      _save(parsePositiveAmount(_amount.text)!);
                    }
                  },
            child: Text(_saving ? strings.saving : strings.saveBudget),
          ),
        ],
      ),
    );
  }
}
