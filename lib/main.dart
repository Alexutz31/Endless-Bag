import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'expenses/expense_category_labels.dart';
import 'expenses/expense_entry_page.dart';
import 'expenses/expense_store.dart';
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

class _TrackerPageState extends State<_TrackerPage> {
  late Future<List<Expense>> _expenses;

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

  Future<void> _addExpense() async {
    final expense = await Navigator.of(context).push<Expense>(
      MaterialPageRoute(builder: (_) => ExpenseEntryPage(store: widget.store)),
    );
    if (mounted && expense != null) {
      _reloadExpenses();
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final strings = S.of(context);
    final categoryLabels = expenseCategoryLabels(strings);
    final amountFormat = NumberFormat(
      '0.00',
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.appTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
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
          final expenses = snapshot.requireData;
          if (expenses.isEmpty) {
            return Center(child: Text(strings.noExpenses));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return Card(
                child: ListTile(
                  title: Text(
                    categoryLabels[expense.category] ?? expense.category,
                  ),
                  subtitle: Text(
                    [
                      localizations.formatMediumDate(expense.date),
                      if (expense.note.isNotEmpty) expense.note,
                    ].join('\n'),
                  ),
                  trailing: Text(
                    amountFormat.format(expense.amountInCents / 100),
                    style: Theme.of(context).textTheme.titleMedium,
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
