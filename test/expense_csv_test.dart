import 'dart:convert';
import 'dart:io';

import 'package:endless_bag/expenses/expense_backup.dart';
import 'package:endless_bag/expenses/expense_csv.dart';
import 'package:endless_bag/expenses/expense_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('writes exact cents, quoted text and literal formula-like fields', () {
    final date = DateTime(2026, 12, 2);
    final bytes = encodeLedgerCsv(
      [
        (
          isIncome: false,
          date: date,
          amountInCents: 99999999999999,
          account: '=Cash',
          category: 'custom:category',
          note: 'First, "quoted"\r\nSecond line',
        ),
        (
          isIncome: true,
          date: date,
          amountInCents: 1,
          account: null,
          category: null,
          note: ' \u200B＋Budget',
        ),
        (
          isIncome: false,
          date: date,
          amountInCents: 12340,
          account: null,
          category: 'Other',
          note: '\t@note',
        ),
      ],
      categoryLabels: {'custom:category': 'Food › @Local'},
      defaultAccount: 'Default account',
    );

    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(
      utf8.decode(bytes),
      'type,date,amount,account,category,note\r\n'
      'expense,2026-12-02,999999999999.99,"\u0027=Cash",'
      '"Food › @Local","First, ""quoted""\r\nSecond line"\r\n'
      'income,2026-12-02,0.01,"","","\u0027 \u200B＋Budget"\r\n'
      'expense,2026-12-02,123.40,"Default account","Other","\u0027\t@note"\r\n',
    );
  });

  test(
    'queries both transaction types and includes both date endpoints',
    () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await Directory.systemTemp.createTemp('endless-csv-');
      await databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() async {
        await databaseFactory.deleteDatabase('endless_bag.db');
        await directory.delete();
      });

      const store = SqliteExpenseStore();
      await store.saveAccount('Cash jar', false);
      final account = (await store.loadAccounts()).last;
      await store.addCategory('Bills, shared');
      final category = (await store.loadCategories()).last;
      final from = DateTime(2026, 11, 30);
      final through = DateTime(2026, 12, 2);
      await store.saveIncome(
        IncomeEntry(amountInCents: 250, date: from, note: 'Opening day'),
      );
      await store.saveIncome(
        IncomeEntry(
          amountInCents: 300,
          date: DateTime(2026, 11, 29, 23, 59, 59),
          note: 'Before range',
        ),
      );
      await store.add(
        Expense(
          accountId: account.id,
          amountInCents: 499,
          category: category.id,
          date: DateTime(2026, 12, 2, 23, 59, 59),
          note: 'Closing day',
        ),
      );
      await store.add(
        Expense(
          amountInCents: 1,
          category: 'Other',
          date: DateTime(2026, 12, 3),
          note: 'After range',
        ),
      );

      final selected = await store.loadCsvTransactions(
        from: from,
        through: through,
      );
      expect(selected.transactions.map((row) => row.note), [
        'Closing day',
        'Opening day',
      ]);
      expect(selected.transactions.first.account, 'Cash jar');
      expect(selected.transactions.first.category, category.id);
      expect(selected.transactions.last.isIncome, isTrue);
      expect(selected.transactions.last.account, isNull);
      expect(selected.transactions.last.category, isNull);
      expect(selected.categories.map((row) => row.id), contains(category.id));
      expect((await store.loadCsvTransactions()).transactions, hasLength(4));

      final empty = await store.loadCsvTransactions(
        from: DateTime(2025, 1, 1),
        through: DateTime(2025, 1, 1),
      );
      expect(empty.transactions, isEmpty);

      final backup = await store.createBackup();
      final restored = jsonDecode(utf8.decode(backup.encode())) as Map;
      final tables = restored['tables'] as Map;
      final expenses = tables['expenses'] as List;
      final income = tables['income_entries'] as List;
      income.first['date'] = '2026-11-30';
      expenses.first['date'] = '2026-12-02T23:59:59Z';
      expenses.last['date'] = '2026-12-03T00:01:00+02:00';
      await store.restoreBackup(
        LedgerBackup.decode(utf8.encode(jsonEncode(restored))),
      );

      final restoredRange = await store.loadCsvTransactions(
        from: from,
        through: through,
      );
      expect(restoredRange.transactions.map((row) => row.note), [
        'Closing day',
        'After range',
        'Opening day',
      ]);
    },
  );
}
