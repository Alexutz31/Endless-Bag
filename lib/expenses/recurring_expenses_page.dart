import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_entry_page.dart';
import 'expense_store.dart';
import 'ledger_style.dart';
import 'local_day_refresh.dart';

class RecurringExpensesPage extends StatefulWidget {
  const RecurringExpensesPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<RecurringExpensesPage> createState() => _RecurringExpensesPageState();
}

class _RecurringExpensesPageState extends State<RecurringExpensesPage> {
  late Future<(List<RecurringExpense>, ExpenseOptions)> _data = _load();
  bool _stopping = false;
  late final LocalDayRefresh _dayRefresh;

  @override
  void initState() {
    super.initState();
    _dayRefresh = LocalDayRefresh(_reload);
  }

  @override
  void dispose() {
    _dayRefresh.dispose();
    super.dispose();
  }

  Future<(List<RecurringExpense>, ExpenseOptions)> _load() =>
      (widget.store.loadRecurringExpenses(), widget.store.loadOptions()).wait;

  void _reload() {
    final data = _load();
    setState(() {
      _data = data;
    });
  }

  Future<void> _edit(ExpenseOptions options, [RecurringExpense? rule]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExpenseEntryPage.recurring(
          store: widget.store,
          options: options,
          rule: rule,
        ),
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _stop(int id) async {
    if (_stopping) return;
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.stopRecurringExpense),
        content: Text(strings.stopRecurringMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.confirmStopRecurring),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _stopping = true);
    try {
      await widget.store.stopRecurringExpense(id);
      if (mounted) _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.recurringStopError)));
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final format = ExpenseAmountFormat(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.recurringExpenses)),
      body: FutureBuilder<(List<RecurringExpense>, ExpenseOptions)>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: Text(strings.recurringLoadError),
              ),
            );
          }
          final (rules, options) = snapshot.requireData;
          final labels = expenseCategoryLabels(strings, options.categories);
          final accounts = {
            for (final account in options.accounts)
              account.id: account.name ?? strings.defaultAccount,
          };
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: 1 + (rules.isEmpty ? 1 : rules.length),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return FilledButton.icon(
                      onPressed: _stopping ? null : () => _edit(options),
                      icon: const Icon(Icons.add),
                      label: Text(strings.addRecurringExpense),
                    );
                  }
                  if (rules.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        strings.noRecurringExpenses,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final rule = rules[index - 1];
                  final expense = rule.expense;
                  final account = accounts[expense.accountId];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: LedgerRowTitle(
                      label: labels[expense.category] ?? expense.category,
                      amount: format.format(expense.amountInCents),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(expenseFrequencyLabel(strings, rule.frequency)),
                        Text(
                          strings.recurringNextOn(
                            localizations.formatMediumDate(expense.date),
                          ),
                        ),
                        if (account != null && accounts.length > 1)
                          Text(account),
                        if (expense.note.isNotEmpty) Text(expense.note),
                      ],
                    ),
                    onTap: _stopping ? null : () => _edit(options, rule),
                    trailing: IconButton(
                      tooltip: strings.stopRecurringExpense,
                      onPressed: _stopping ? null : () => _stop(rule.id!),
                      icon: const Icon(Icons.stop_circle_outlined),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
