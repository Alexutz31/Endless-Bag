import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:endless_bag/expenses/expense_backup.dart';
import 'package:endless_bag/expenses/expense_recurrence.dart';
import 'package:endless_bag/expenses/expense_store.dart';
import 'package:endless_bag/settings/app_language.dart';
import 'package:endless_bag/settings/display_currency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> _readJson(Uint8List bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

void main() {
  const store = SqliteExpenseStore();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final directory = await Directory.systemTemp.createTemp('endless-backup-');
    await databaseFactory.setDatabasesPath(directory.path);
    addTearDown(() async {
      await databaseFactory.deleteDatabase('endless_bag.db');
      await directory.delete();
    });
  });

  test('round trips every ledger table and recurring progress', () async {
    final today = DateTime.now();
    final date = DateTime(today.year, today.month, today.day);
    await store.saveAccount('Travel', false);
    await store.addCategory('Trips');
    final trips = (await store.loadCategories()).last;
    await store.addCategory('Tickets', parentId: trips.id);
    final tickets = (await store.loadCategories()).last;
    final account = (await store.loadAccounts()).last;

    await store.add(
      Expense(
        accountId: account.id,
        amountInCents: 12345,
        category: tickets.id,
        date: date,
        note: 'Line one, "quoted"\nLine two',
      ),
    );
    await store.saveIncome(
      IncomeEntry(amountInCents: 20000, date: date, note: 'Income'),
    );
    await store.saveMonthlyBudget(40000);
    await store.saveCategoryBudget(tickets.id, 5000);
    await store.saveRecurringExpense(
      RecurringExpense(
        expense: Expense(
          accountId: account.id,
          amountInCents: 500,
          category: tickets.id,
          date: date,
          note: 'Weekly fare',
        ),
        frequency: ExpenseFrequency.weekly,
      ),
    );
    final snapshot = await store.createBackup();
    final original = _readJson(snapshot.encode());
    final entries = original['tables']['recurring_expenses'] as List;
    expect(entries.single['next_index'], 1);

    final timestamp = DateTime.utc(2026, 12, 2, 10);
    await store.recordBackupExport(timestamp);
    final expense = (await store.load()).first;
    await store.delete(expense.id!);
    await store.saveMonthlyBudget(null);
    await store.saveIncome(
      IncomeEntry(amountInCents: 600, date: date, note: 'After export'),
    );

    final decoded = LedgerBackup.decode(snapshot.encode());
    await store.validateBackup(decoded);
    expect(await store.loadMonthlyBudget(), isNull);
    await store.restoreBackup(decoded);

    final restored = await store.createBackup();
    expect(_readJson(restored.encode()), original);
    expect((await store.load()).length, 2);
    expect((await store.load()).length, 2);
    expect(await store.lastBackupExport(), timestamp);
  });

  test('rejects recurring progress outside the supported date range', () async {
    final snapshot = await store.createBackup();
    final candidate = _readJson(snapshot.encode());
    candidate['tables']['recurring_expenses'] = [
      {
        'id': 1,
        'amount_in_cents': 100,
        'category': 'Other',
        'account_id': 1,
        'start_date': '2026-01-01T00:00:00.000',
        'note': '',
        'frequency': 'yearly',
        'next_index': 1000000,
      },
    ];

    expect(
      () => LedgerBackup.decode(utf8.encode(jsonEncode(candidate))),
      throwsFormatException,
    );
    expect((await store.createBackup()).encode(), snapshot.encode());
  });

  test('rejects invalid formats and rolls back an invalid ledger', () async {
    await store.add(
      Expense(
        amountInCents: 100,
        category: 'Other',
        date: DateTime(2026, 11, 12),
        note: 'Keep this',
      ),
    );
    final snapshot = await store.createBackup();
    final valid = _readJson(snapshot.encode());
    final candidate = _readJson(snapshot.encode());
    expect(() => LedgerBackup.decode(utf8.encode('{')), throwsFormatException);
    expect(
      () => LedgerBackup.decode(
        utf8.encode(jsonEncode({...valid, 'version': 2})),
      ),
      throwsFormatException,
    );

    for (final modification in {
      'amount_in_cents': 100000000000000,
      'date': '1899-12-31T00:00:00.000',
    }.entries) {
      final badValue = _readJson(snapshot.encode());
      final expenses = badValue['tables']['expenses'] as List;
      expenses.single[modification.key] = modification.value;
      expect(
        () => LedgerBackup.decode(utf8.encode(jsonEncode(badValue))),
        throwsFormatException,
      );
    }

    final missingCategories = _readJson(snapshot.encode());
    missingCategories['tables']['expense_categories'] = [];
    await expectLater(
      store.validateBackup(
        LedgerBackup.decode(utf8.encode(jsonEncode(missingCategories))),
      ),
      throwsFormatException,
    );

    final expenses = candidate['tables']['expenses'] as List;
    expenses.single['account_id'] = 999;
    final invalid = LedgerBackup.decode(utf8.encode(jsonEncode(candidate)));
    await expectLater(
      store.validateBackup(invalid),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      store.restoreBackup(invalid),
      throwsA(isA<DatabaseException>()),
    );
    expect(_readJson((await store.createBackup()).encode()), valid);
  });

  test('migrates v8 and persists app preferences independently', () async {
    await store.saveMonthlyBudget(1234);
    final backup = await store.createBackup();
    final db = await openDatabase('endless_bag.db');
    await db.execute('DROP TABLE app_preferences');
    await db.setVersion(8);
    await db.close();

    expect(await store.loadDisplayCurrency(), DisplayCurrency.none);
    expect(await store.loadMonthlyBudget(), 1234);
    expect(await store.loadAppLanguage(), AppLanguage.device);
    await store.saveDisplayCurrency(DisplayCurrency.ron);
    await store.saveAppLanguage(AppLanguage.romanian);
    await (await openDatabase('endless_bag.db')).close();
    expect(await store.loadDisplayCurrency(), DisplayCurrency.ron);

    expect(await store.loadAppLanguage(), AppLanguage.romanian);
    await store.restoreBackup(backup);
    expect(await store.loadAppLanguage(), AppLanguage.romanian);
    await store.saveAppLanguage(AppLanguage.device);
    expect(await store.loadAppLanguage(), AppLanguage.device);
    expect(await store.loadDisplayCurrency(), DisplayCurrency.ron);
    expect(await store.loadMonthlyBudget(), 1234);
    await store.saveDisplayCurrency(DisplayCurrency.none);
    expect(await store.loadDisplayCurrency(), DisplayCurrency.none);
  });

  test(
    'adds export metadata to an existing ledger without changing records',
    () async {
      await store.saveMonthlyBudget(900);
      final db = await openDatabase('endless_bag.db');
      await db.execute('DROP TABLE backup_metadata');
      await db.execute('DROP TABLE app_preferences');
      await db.setVersion(7);
      await db.close();

      expect(await store.lastBackupExport(), isNull);
      expect(await store.loadMonthlyBudget(), 900);
    },
  );
}
