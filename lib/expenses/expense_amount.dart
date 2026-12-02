import 'package:intl/intl.dart';

const maxExpenseAmountInCents = 99999999999999;

final _amountPattern = RegExp(r'^(\d{0,12})(?:[.,](\d{1,2}))?$');

int? parsePositiveAmount(String input) {
  final match = _amountPattern.firstMatch(input.trim());
  if (match == null) return null;
  final whole = int.tryParse(match[1]!) ?? 0;
  final fraction = int.parse((match[2] ?? '').padRight(2, '0'));
  final cents = whole * 100 + fraction;
  return cents > 0 && cents <= maxExpenseAmountInCents ? cents : null;
}

class ExpenseAmountFormat {
  ExpenseAmountFormat(String locale, {this.currencyCode})
    : _whole = NumberFormat('0', locale),
      _fraction = NumberFormat('00', locale);

  final NumberFormat _whole;
  final NumberFormat _fraction;

  final String? currencyCode;

  String format(int cents, {bool showPlus = false}) {
    final sign = cents < 0
        ? _whole.symbols.MINUS_SIGN
        : cents > 0 && showPlus
        ? _whole.symbols.PLUS_SIGN
        : '';
    final amount =
        '$sign${_whole.format((cents ~/ 100).abs())}'
        '${_whole.symbols.DECIMAL_SEP}'
        '${_fraction.format(cents.remainder(100).abs())}';
    final code = currencyCode;
    return code == null ? amount : '$amount $code';
  }
}
