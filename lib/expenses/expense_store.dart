import 'package:sqflite/sqflite.dart';

class Expense {
  const Expense({
    this.id,
    required this.amountInCents,
    required this.category,
    required this.date,
    required this.note,
  });

  final int? id;
  final int amountInCents;
  final String category;
  final DateTime date;
  final String note;
}

abstract interface class ExpenseStore {
  Future<List<Expense>> load();
  Future<void> add(Expense expense);
  Future<void> update(int id, Expense expense);
  Future<void> delete(int id);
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
          id: row['id'] as int,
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
    await db.insert('expenses', _values(expense));
  }

  @override
  Future<void> update(int id, Expense expense) async {
    final db = await _open();
    final updated = await db.update(
      'expenses',
      _values(expense),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated != 1) throw StateError('Expense $id no longer exists');
  }

  @override
  Future<void> delete(int id) async {
    final db = await _open();
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object> _values(Expense expense) => {
    'amount_in_cents': expense.amountInCents,
    'category': expense.category,
    'date': expense.date.toIso8601String(),
    'note': expense.note,
  };
}
