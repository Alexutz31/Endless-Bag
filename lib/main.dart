import 'package:flutter/material.dart';

import 'expenses/expense_entry_page.dart';
import 'expenses/expense_store.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.store = const SqliteExpenseStore()});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endless Bag',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Endless Bag')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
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
                child: const Text('Could not load expenses. Retry'),
              ),
            );
          }
          final expenses = snapshot.requireData;
          if (expenses.isEmpty) {
            return const Center(child: Text('No expenses yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return Card(
                child: ListTile(
                  title: Text(expense.category),
                  subtitle: Text(
                    [
                      localizations.formatMediumDate(expense.date),
                      if (expense.note.isNotEmpty) expense.note,
                    ].join('\n'),
                  ),
                  trailing: Text(
                    expense.displayAmount,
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
