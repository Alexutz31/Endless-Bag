import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Romanian translates every Flutter Intl message and placeholder', () {
    Map<String, dynamic> read(String locale) =>
        jsonDecode(File('lib/l10n/intl_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;

    final english = read('en');
    final romanian = read('ro');
    expect(romanian['@@locale'], 'ro');
    expect(romanian.keys.toSet(), english.keys.toSet());
    final placeholders = RegExp(r'\{[a-zA-Z_][a-zA-Z0-9_]*\}');
    for (final key in english.keys.where((key) => !key.startsWith('@'))) {
      final translation = romanian[key] as String;
      expect(translation.trim(), isNotEmpty, reason: key);
      expect(
        placeholders.allMatches(translation).map((match) => match[0]).toSet(),
        placeholders
            .allMatches(english[key] as String)
            .map((match) => match[0])
            .toSet(),
        reason: key,
      );
    }
  });
}
