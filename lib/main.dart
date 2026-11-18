import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'expenses/expense_amount.dart';
import 'expenses/expense_category_labels.dart';
import 'expenses/expense_entry_page.dart';
import 'expenses/expense_store.dart';
import 'expenses/monthly_overview_page.dart';
import 'generated/l10n.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.store = const SqliteExpenseStore()});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => S.of(context).appTitle,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF226758)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: _TrackerPage(store: store),
    );
  }
}

class _TrackerPage extends StatefulWidget {
  const _TrackerPage({required this.store});

  final ExpenseStore store;

  @override
  State<_TrackerPage> createState() => _TrackerPageState();
}

enum _ExpenseAction { edit, delete }

class _TrackerPageState extends State<_TrackerPage> {
  late Future<List<Expense>> _expenses;
  String _categoryFilter = '';
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _expenses = widget.store.load();
  }

  void _reloadExpenses() {
    final expenses = widget.store.load();
    setState(() {
      _expenses = expenses;
    });
  }

  Future<void> _openExpenseForm([Expense? expense]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExpenseEntryPage(store: widget.store, expense: expense),
      ),
    );
    if (mounted && saved == true) {
      _reloadExpenses();
    }
  }

  Future<void> _deleteExpense(int id) async {
    if (_deleting) return;
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deleteExpenseTitle),
        content: Text(strings.deleteExpenseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.confirmDelete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await widget.store.delete(id);
      if (mounted) _reloadExpenses();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).expenseDeleteError)));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final strings = S.of(context);
    final categoryLabels = expenseCategoryLabels(strings);
    final amountFormat = ExpenseAmountFormat(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appTitle),
        actions: [
          TextButton(
            onPressed: _deleting
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => MonthlyOverviewPage(store: widget.store),
                    ),
                  ),
            child: Text(strings.thisMonth),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _deleting ? null : _openExpenseForm,
        icon: const Icon(Icons.add),
        label: Text(strings.addExpense),
      ),
      body: FutureBuilder<List<Expense>>(
        future: _expenses,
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
          final expenses = snapshot.requireData.toList()
            ..sort((left, right) {
              final byDate = right.date.compareTo(left.date);
              if (byDate != 0) return byDate;
              return (right.id ?? 0).compareTo(left.id ?? 0);
            });
          final filters = {
            '': strings.allCategories,
            ...categoryLabels,
            for (final expense in expenses)
              expense.category:
                  categoryLabels[expense.category] ?? expense.category,
          };
          // Keep the selection available when editing or deleting its last row.
          if (_categoryFilter.isNotEmpty) {
            filters.putIfAbsent(_categoryFilter, () => _categoryFilter);
          }
          final total = expenses.fold<int>(
            0,
            (sum, expense) => sum + expense.amountInCents,
          );
          final visibleExpenses = _categoryFilter.isEmpty
              ? expenses
              : expenses
                    .where((expense) => expense.category == _categoryFilter)
                    .toList();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount:
                1 + (visibleExpenses.isEmpty ? 1 : visibleExpenses.length),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.totalSpending),
                      Text(
                        amountFormat.format(total),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _categoryFilter,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: strings.filterByCategory,
                        ),
                        items: [
                          for (final filter in filters.entries)
                            DropdownMenuItem(
                              value: filter.key,
                              child: Text(filter.value),
                            ),
                        ],
                        onChanged: (value) => setState(() {
                          _categoryFilter = value ?? '';
                        }),
                      ),
                    ],
                  ),
                );
              }
              if (visibleExpenses.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      _categoryFilter.isEmpty
                          ? strings.noExpenses
                          : strings.noMatchingExpenses,
                    ),
                  ),
                );
              }
              final expense = visibleExpenses[index - 1];
              final id = expense.id;
              return Card(
                child: ListTile(
                  onTap: id == null || _deleting
                      ? null
                      : () => _openExpenseForm(expense),
                  title: Text(
                    categoryLabels[expense.category] ?? expense.category,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.formatMediumDate(expense.date)),
                      Text(amountFormat.format(expense.amountInCents)),
                      if (expense.note.isNotEmpty) Text(expense.note),
                    ],
                  ),
                  trailing: id == null
                      ? null
                      : PopupMenuButton<_ExpenseAction>(
                          tooltip: strings.expenseActions,
                          icon: Icon(
                            Icons.more_vert,
                            semanticLabel: strings.expenseActions,
                          ),
                          enabled: !_deleting,
                          onSelected: (action) {
                            switch (action) {
                              case _ExpenseAction.edit:
                                _openExpenseForm(expense);
                              case _ExpenseAction.delete:
                                _deleteExpense(id);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: _ExpenseAction.edit,
                              child: Text(strings.editExpense),
                            ),
                            PopupMenuItem(
                              value: _ExpenseAction.delete,
                              child: Text(strings.deleteExpense),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
