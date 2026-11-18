import 'package:sqflite/sqflite.dart';

class ExpenseAccount {
  const ExpenseAccount(this.id, this.name, this.includedInTotals);

  static const defaultId = 1;
  final int id;
  final String? name;
  final bool includedInTotals;
}

class Expense {
  const Expense({
    this.id,
    this.accountId = ExpenseAccount.defaultId,
    required this.amountInCents,
    required this.category,
    required this.date,
    required this.note,
  });

  final int? id;
  final int accountId;
  final int amountInCents;
  final String category;
  final DateTime date;
  final String note;
}

abstract interface class ExpenseStore {
  Future<List<Expense>> load();
  Future<List<ExpenseAccount>> loadAccounts();
  Future<void> saveAccount(String? name, bool includedInTotals, {int? id});
  Future<void> add(Expense expense);
  Future<void> update(int id, Expense expense);
  Future<void> delete(int id);
  Future<int?> loadMonthlyBudget();
  Future<void> saveMonthlyBudget(int? amountInCents);
  Future<Map<String, int>> loadCategoryBudgets();
  Future<void> saveCategoryBudget(String category, int? amountInCents);
}

typedef ExpenseLedger = ({
  List<Expense> expenses,
  List<ExpenseAccount> accounts,
});

extension ExpenseLedgerLoading on ExpenseStore {
  Future<ExpenseLedger> loadLedger({
    Future<List<ExpenseAccount>>? accounts,
  }) async {
    final (expenses, loadedAccounts) = await (
      load(),
      accounts ?? loadAccounts(),
    ).wait;
    return (expenses: expenses, accounts: loadedAccounts);
  }
}

class SqliteExpenseStore implements ExpenseStore {
  const SqliteExpenseStore();

  Future<Database> _open() => openDatabase(
    'endless_bag.db',
    version: 4,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, _) async {
      await _createAccounts(db);
      await _createExpenses(db);
      await _createBudgetTable(db);
      await _createCategoryBudgetTable(db);
    },
    onUpgrade: (db, oldVersion, _) async {
      if (oldVersion < 2) await _createBudgetTable(db);
      if (oldVersion < 3) await _createCategoryBudgetTable(db);
      if (oldVersion < 4) {
        await _createAccounts(db);
        await db.execute('ALTER TABLE expenses RENAME TO legacy_expenses');
        await _createExpenses(db);
        await db.execute(
          '''
          INSERT INTO expenses (id, amount_in_cents, category, date, note, account_id)
          SELECT id, amount_in_cents, category, date, note, ? FROM legacy_expenses
        ''',
          [ExpenseAccount.defaultId],
        );
        await db.execute('DROP TABLE legacy_expenses');
      }
    },
  );

  Future<void> _createAccounts(Database db) async {
    await db.execute('''
      CREATE TABLE expense_accounts (
        id INTEGER PRIMARY KEY,
        name TEXT COLLATE NOCASE UNIQUE,
        included_in_totals INTEGER NOT NULL CHECK (included_in_totals IN (0, 1)),
        CHECK ((name IS NULL AND id = 1) OR (name IS NOT NULL AND length(trim(name)) > 0))
      )
    ''');
    await db.insert('expense_accounts', {
      'id': ExpenseAccount.defaultId,
      'included_in_totals': 1,
    });
  }

  Future<void> _createExpenses(Database db) => db.execute('''
    CREATE TABLE expenses (
      id INTEGER PRIMARY KEY,
      amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0),
      category TEXT NOT NULL,
      date TEXT NOT NULL,
      note TEXT NOT NULL,
      account_id INTEGER NOT NULL REFERENCES expense_accounts(id)
    )
  ''');

  Future<void> _createBudgetTable(Database db) => db.execute('''
    CREATE TABLE monthly_budget (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0)
    )
  ''');

  Future<void> _createCategoryBudgetTable(Database db) => db.execute('''
    CREATE TABLE category_budgets (
      category TEXT PRIMARY KEY NOT NULL,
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
          accountId: row['account_id'] as int,
          amountInCents: row['amount_in_cents'] as int,
          category: row['category'] as String,
          date: DateTime.parse(row['date'] as String),
          note: row['note'] as String,
        ),
    ];
  }

  @override
  Future<List<ExpenseAccount>> loadAccounts() async {
    final db = await _open();
    final rows = await db.query('expense_accounts', orderBy: 'id');
    return [
      for (final row in rows)
        ExpenseAccount(
          row['id'] as int,
          row['name'] as String?,
          row['included_in_totals'] == 1,
        ),
    ];
  }

  @override
  Future<void> saveAccount(
    String? name,
    bool includedInTotals, {
    int? id,
  }) async {
    final db = await _open();
    final values = {
      'name': name?.trim(),
      'included_in_totals': includedInTotals ? 1 : 0,
    };
    if (id == null) {
      await db.insert('expense_accounts', values);
      return;
    }
    final updated = await db.update(
      'expense_accounts',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated != 1) throw StateError('Account $id no longer exists');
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

  @override
  Future<Map<String, int>> loadCategoryBudgets() async {
    final db = await _open();
    final rows = await db.query('category_budgets');
    return {
      for (final row in rows)
        row['category'] as String: row['amount_in_cents'] as int,
    };
  }

  @override
  Future<void> saveCategoryBudget(String category, int? amountInCents) async {
    final db = await _open();
    if (amountInCents == null) {
      await db.delete(
        'category_budgets',
        where: 'category = ?',
        whereArgs: [category],
      );
      return;
    }
    await db.insert('category_budgets', {
      'category': category,
      'amount_in_cents': amountInCents,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Map<String, Object> _values(Expense expense) => {
    'amount_in_cents': expense.amountInCents,
    'category': expense.category,
    'date': expense.date.toIso8601String(),
    'note': expense.note,
    'account_id': expense.accountId,
  };
}
