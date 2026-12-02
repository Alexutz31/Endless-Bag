import 'dart:convert';
import 'dart:typed_data';

import 'expense_store.dart';

final _formulaPrefix = RegExp(
  r'^[\s\u0000-\u0020\u007F-\u009F\u200B-\u200F\u202A-\u202E\u2060-\u206F\uFEFF]*[=+\-@＝＋－＠]|^[\t\r\n]',
);

Uint8List encodeLedgerCsv(
  Iterable<LedgerCsvTransaction> transactions, {
  required Map<String, String> categoryLabels,
  required String defaultAccount,
}) {
  final csv = StringBuffer('\uFEFFtype,date,amount,account,category,note\r\n');
  for (final transaction in transactions) {
    final category = transaction.category;
    final date = transaction.date;
    final cents = transaction.amountInCents;
    final amount =
        '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
    final day =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    csv
      ..write(transaction.isIncome ? 'income' : 'expense')
      ..write(',$day,$amount,')
      ..write(
        _text(
          transaction.isIncome ? '' : transaction.account ?? defaultAccount,
        ),
      )
      ..write(',')
      ..write(
        _text(category == null ? '' : categoryLabels[category] ?? category),
      )
      ..write(',')
      ..write(_text(transaction.note))
      ..write('\r\n');
  }
  return utf8.encode(csv.toString());
}

String _text(String value) {
  final escaped = value.replaceAll('"', '""');
  final prefix = _formulaPrefix.hasMatch(value) ? "'" : '';
  return '"$prefix$escaped"';
}
