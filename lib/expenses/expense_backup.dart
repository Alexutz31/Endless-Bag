import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import 'expense_amount.dart';
import 'expense_recurrence.dart';

abstract interface class LedgerBackupStore {
  Future<LedgerBackup> createBackup();
  Future<DateTime?> lastBackupExport();
  Future<void> recordBackupExport(DateTime date);
  Future<void> validateBackup(LedgerBackup backup);
  Future<void> restoreBackup(LedgerBackup backup);
}

const maxLedgerBackupBytes = 25 * 1024 * 1024;

class LedgerBackup {
  LedgerBackup._(this._tables);

  static const _format = 'endless-bag-ledger';
  static const _version = 1;

  // Dependency order permits foreign key checks throughout the replacement.
  static const _columns = {
    'expense_accounts': ['id', 'name', 'included_in_totals'],
    'expense_categories': ['id', 'name', 'parent_id'],
    'expenses': [
      'id',
      'amount_in_cents',
      'category',
      'date',
      'note',
      'account_id',
    ],
    'income_entries': ['id', 'amount_in_cents', 'date', 'note'],
    'monthly_budget': ['id', 'amount_in_cents'],
    'category_budgets': ['category', 'amount_in_cents'],
    'recurring_expenses': [
      'id',
      'amount_in_cents',
      'category',
      'account_id',
      'start_date',
      'note',
      'frequency',
      'next_index',
    ],
  };

  final Map<String, List<Map<String, Object?>>> _tables;

  static Future<LedgerBackup> capture(DatabaseExecutor db) async =>
      LedgerBackup._({
        for (final table in _columns.entries)
          table.key: await db.query(
            table.key,
            columns: table.value,
            orderBy: 'rowid',
          ),
      });

  Uint8List encode() {
    final bytes = utf8.encode(
      jsonEncode({'format': _format, 'version': _version, 'tables': _tables}),
    );
    if (bytes.length > maxLedgerBackupBytes) {
      throw const FormatException('Backup exceeds the file size limit');
    }
    return bytes;
  }

  factory LedgerBackup.decode(Uint8List bytes) {
    if (bytes.length > maxLedgerBackupBytes) {
      throw const FormatException('Backup exceeds the file size limit');
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map<String, dynamic> ||
        data['format'] != _format ||
        data['version'] is! int ||
        data['version'] != _version) {
      throw const FormatException('Unsupported backup format');
    }
    final tables = data['tables'];
    if (tables is! Map<String, dynamic> || tables.length != _columns.length) {
      throw const FormatException('Invalid backup tables');
    }
    final rowsByTable = <String, List<Map<String, Object?>>>{};
    for (final table in _columns.entries) {
      final rows = tables[table.key];
      if (rows is! List) throw const FormatException('Missing backup table');
      rowsByTable[table.key] = [
        for (final row in rows) _checkRow(row, table.value),
      ];
    }
    return LedgerBackup._(rowsByTable);
  }

  static Map<String, Object?> _checkRow(Object? row, List<String> columns) {
    if (row is! Map<String, dynamic> || row.length != columns.length) {
      throw const FormatException('Invalid backup row');
    }
    for (final column in columns) {
      if (!row.containsKey(column)) {
        throw const FormatException('Missing backup column');
      }
      final value = row[column];
      final valid = switch (column) {
        'id' when columns.contains('parent_id') => value is String,
        'id' || 'account_id' => value is int && value > 0,
        'amount_in_cents' =>
          value is int && value > 0 && value <= maxExpenseAmountInCents,
        'included_in_totals' => value is int && (value == 0 || value == 1),
        'next_index' => value is int && value >= 0,
        'name' || 'parent_id' => value == null || value is String,
        'date' || 'start_date' => value is String && _validLedgerDate(value),
        'frequency' => ExpenseFrequency.values.any(
          (frequency) => frequency.name == value,
        ),
        _ => value is String,
      };
      if (!valid) throw const FormatException('Invalid backup value');
    }
    if (row.containsKey('next_index')) _checkRecurringProgress(row);
    return row;
  }

  static void _checkRecurringProgress(Map<String, Object?> row) {
    final start = DateTime.parse(row['start_date'] as String);
    final frequency = ExpenseFrequency.values.byName(
      row['frequency'] as String,
    );
    final index = row['next_index'] as int;
    final yearsRemaining = 9999 - start.year;
    final maxIndex = switch (frequency) {
      ExpenseFrequency.weekly =>
        DateTime.utc(9999, 12, 31)
                .difference(DateTime.utc(start.year, start.month, start.day))
                .inDays ~/
            7,
      ExpenseFrequency.monthly => yearsRemaining * 12 + 12 - start.month,
      ExpenseFrequency.yearly => yearsRemaining,
    };
    if (index > maxIndex) {
      throw const FormatException('Invalid recurring progress');
    }
  }

  static bool _validLedgerDate(String value) {
    final date = DateTime.tryParse(value);
    return date != null && date.year >= 1900 && date.year <= 9999;
  }

  // This method is always run inside a transaction by the store.
  Future<void> replaceLedger(
    Transaction txn, {
    required int defaultAccountId,
    required Set<String> defaultCategoryIds,
  }) async {
    final accounts = _tables['expense_accounts']!;
    final categories = _tables['expense_categories']!;
    final roots = categories.where((row) => row['parent_id'] == null);
    final rootIds = roots.map((row) => row['id']).toSet();
    if (!accounts.any((row) => row['id'] == defaultAccountId) ||
        !rootIds.containsAll(defaultCategoryIds) ||
        categories.any(
          (row) =>
              row['parent_id'] != null && !rootIds.contains(row['parent_id']),
        )) {
      throw const FormatException('Invalid account or category hierarchy');
    }

    final batch = txn.batch();
    for (final table in _columns.keys.toList().reversed) {
      if (table == 'expense_categories') {
        batch.delete(table, where: 'parent_id IS NOT NULL');
      }
      batch.delete(table);
    }
    for (final table in _columns.keys) {
      final rows = table == 'expense_categories'
          ? [...roots, ...categories.where((row) => row['parent_id'] != null)]
          : _tables[table]!;
      for (final row in rows) {
        batch.insert(table, row);
      }
    }
    await batch.commit(noResult: true);
  }
}
