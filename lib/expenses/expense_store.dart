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
  Future<int?> loadMonthlyBudget();
  Future<void> saveMonthlyBudget(int? amountInCents);
}

class SqliteExpenseStore implements ExpenseStore {
  const SqliteExpenseStore();

  Future<Database> _open() => openDatabase(
    'endless_bag.db',
    version: 2,
    onCreate: (db, _) async {
      await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY,
        amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0),
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL
      )
    ''');
      await _createBudgetTable(db);
    },
    onUpgrade: (db, oldVersion, _) async {
      if (oldVersion < 2) await _createBudgetTable(db);
    },
  );

  Future<void> _createBudgetTable(Database db) => db.execute('''
    CREATE TABLE monthly_budget (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0)
    )
  ''');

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

  @override
  Future<int?> loadMonthlyBudget() async {
    final db = await _open();
    final rows = await db.query('monthly_budget', columns: ['amount_in_cents']);
    return rows.singleOrNull?['amount_in_cents'] as int?;
  }

  @override
  Future<void> saveMonthlyBudget(int? amountInCents) async {
    final db = await _open();
    if (amountInCents == null) {
      await db.delete('monthly_budget');
      return;
    }
    await db.insert('monthly_budget', {
      'id': 1,
      'amount_in_cents': amountInCents,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Map<String, Object> _values(Expense expense) => {
    'amount_in_cents': expense.amountInCents,
    'category': expense.category,
    'date': expense.date.toIso8601String(),
    'note': expense.note,
  };
}
