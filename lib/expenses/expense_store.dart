import 'package:sqflite/sqflite.dart';

class Expense {
  const Expense({
    required this.amountInCents,
    required this.category,
    required this.date,
    required this.note,
  });

  final int amountInCents;
  final String category;
  final DateTime date;
  final String note;

  String get displayAmount =>
      '${amountInCents ~/ 100}.${(amountInCents % 100).toString().padLeft(2, '0')}';
}

abstract interface class ExpenseStore {
  Future<List<Expense>> load();
  Future<void> add(Expense expense);
}

class SqliteExpenseStore implements ExpenseStore {
  const SqliteExpenseStore();

  Future<Database> _open() => openDatabase(
    'endless_bag.db',
    version: 1,
    onCreate: (db, _) => db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY,
        amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0),
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL
      )
    '''),
  );

  @override
  Future<List<Expense>> load() async {
    final db = await _open();
    final rows = await db.query('expenses', orderBy: 'id DESC');
    return [
      for (final row in rows)
        Expense(
          amountInCents: row['amount_in_cents'] as int,
          category: row['category'] as String,
          date: DateTime.parse(row['date'] as String),
          note: row['note'] as String,
        ),
    ];
  }

  @override
  Future<void> add(Expense expense) async {
    final db = await _open();
    await db.insert('expenses', {
      'amount_in_cents': expense.amountInCents,
      'category': expense.category,
      'date': expense.date.toIso8601String(),
      'note': expense.note,
    });
  }
}
