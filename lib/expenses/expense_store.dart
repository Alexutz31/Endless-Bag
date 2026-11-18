import 'package:sqflite/sqflite.dart';

class ExpenseAccount {
  const ExpenseAccount(this.id, this.name, this.includedInTotals);

  static const defaultId = 1;
  final int id;
  final String? name;
  final bool includedInTotals;
}

class ExpenseCategory {
  const ExpenseCategory(this.id, {this.name, this.parentId});

  static const defaults = [
    ExpenseCategory('Food & drink'),
    ExpenseCategory('Transport'),
    ExpenseCategory('Shopping'),
    ExpenseCategory('Bills'),
    ExpenseCategory('Entertainment'),
    ExpenseCategory('Other'),
  ];

  final String id;
  final String? name;
  final String? parentId;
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

class IncomeEntry {
  const IncomeEntry({
    this.id,
    required this.amountInCents,
    required this.date,
    required this.note,
  });

  final int? id;
  final int amountInCents;
  final DateTime date;
  final String note;
}

abstract interface class ExpenseStore {
  Future<List<Expense>> load();
  Future<List<IncomeEntry>> loadIncome();
  Future<void> saveIncome(IncomeEntry entry);
  Future<void> deleteIncome(int id);
  Future<List<ExpenseAccount>> loadAccounts();
  Future<List<ExpenseCategory>> loadCategories();
  Future<void> addCategory(String name, {String? parentId});
  Future<void> renameCategory(String id, String name);
  Future<void> saveAccount(String? name, bool includedInTotals, {int? id});
  Future<void> add(Expense expense);
  Future<void> update(int id, Expense expense);
  Future<void> delete(int id);
  Future<int?> loadMonthlyBudget();
  Future<void> saveMonthlyBudget(int? amountInCents);
  Future<Map<String, int>> loadCategoryBudgets();
  Future<void> saveCategoryBudget(String category, int? amountInCents);
}

typedef ExpenseOptions = ({
  List<ExpenseAccount> accounts,
  List<ExpenseCategory> categories,
});
typedef ExpenseLedger = ({List<Expense> expenses, ExpenseOptions options});

extension ExpenseLedgerLoading on ExpenseStore {
  Future<ExpenseOptions> loadOptions() async {
    final (accounts, categories) = await (
      loadAccounts(),
      loadCategories(),
    ).wait;
    return (accounts: accounts, categories: categories);
  }

  Future<ExpenseLedger> loadLedger({Future<ExpenseOptions>? options}) async {
    final (expenses, loadedOptions) = await (
      load(),
      options ?? loadOptions(),
    ).wait;
    return (expenses: expenses, options: loadedOptions);
  }
}

class SqliteExpenseStore implements ExpenseStore {
  const SqliteExpenseStore();

  Future<Database> _open() => openDatabase(
    'endless_bag.db',
    version: 6,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, _) async {
      await _createAccounts(db);
      await _createExpenses(db);
      await _createBudgetTable(db);
      await _createCategoryBudgetTable(db);
      await _createCategories(db);
      await _createIncome(db);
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
      if (oldVersion < 5) await _createCategories(db);
      if (oldVersion < 6) await _createIncome(db);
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

  Future<void> _createIncome(Database db) => db.execute('''
    CREATE TABLE income_entries (
      id INTEGER PRIMARY KEY,
      amount_in_cents INTEGER NOT NULL CHECK (amount_in_cents > 0),
      date TEXT NOT NULL,
      note TEXT NOT NULL
    )
  ''');

  @override
  Future<List<IncomeEntry>> loadIncome() async {
    final db = await _open();
    final rows = await db.query(
      'income_entries',
      orderBy: 'date DESC, id DESC',
    );
    return [
      for (final row in rows)
        IncomeEntry(
          id: row['id'] as int,
          amountInCents: row['amount_in_cents'] as int,
          date: DateTime.parse(row['date'] as String),
          note: row['note'] as String,
        ),
    ];
  }

  @override
  Future<void> saveIncome(IncomeEntry entry) async {
    final db = await _open();
    final values = {
      'amount_in_cents': entry.amountInCents,
      'date': entry.date.toIso8601String(),
      'note': entry.note,
    };
    final id = entry.id;
    if (id == null) {
      await db.insert('income_entries', values);
      return;
    }
    final updated = await db.update(
      'income_entries',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated != 1) throw StateError('Income entry no longer exists');
  }

  @override
  Future<void> deleteIncome(int id) async {
    final db = await _open();
    await db.delete('income_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _createCategories(Database db) async {
    await db.execute('''
      CREATE TABLE expense_categories (
        id TEXT PRIMARY KEY NOT NULL DEFAULT ('custom:' || lower(hex(randomblob(16)))),
        name TEXT COLLATE NOCASE CHECK (name IS NULL OR length(trim(name)) > 0),
        parent_id TEXT REFERENCES expense_categories(id),
        UNIQUE (parent_id, name)
      )
    ''');
    await db.execute('''
      CREATE UNIQUE INDEX expense_category_root_name
      ON expense_categories (name) WHERE parent_id IS NULL
    ''');
    final batch = db.batch();
    for (final category in ExpenseCategory.defaults) {
      batch.insert('expense_categories', {'id': category.id});
    }
    batch.execute('''
      INSERT OR IGNORE INTO expense_categories (id)
      SELECT category FROM expenses UNION SELECT category FROM category_budgets
    ''');
    await batch.commit(noResult: true);
  }

  @override
  Future<List<ExpenseCategory>> loadCategories() async {
    final db = await _open();
    final rows = await db.query('expense_categories', orderBy: 'rowid');
    return [
      for (final row in rows)
        ExpenseCategory(
          row['id'] as String,
          name: row['name'] as String?,
          parentId: row['parent_id'] as String?,
        ),
    ];
  }

  @override
  Future<void> addCategory(String name, {String? parentId}) async {
    final db = await _open();
    if (parentId != null) {
      final parent = await db.query(
        'expense_categories',
        columns: ['id'],
        where: 'id = ? AND parent_id IS NULL',
        whereArgs: [parentId],
        limit: 1,
      );
      if (parent.isEmpty) throw StateError('Invalid parent category');
    }
    await db.insert('expense_categories', {
      'name': name.trim(),
      'parent_id': parentId,
    });
  }

  @override
  Future<void> renameCategory(String id, String name) async {
    final db = await _open();
    final updated = await db.update(
      'expense_categories',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated != 1) throw StateError('Category does not exist');
  }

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
