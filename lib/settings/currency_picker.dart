import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'display_currency.dart';

Future<DisplayCurrency?> showCurrencyPicker(
  BuildContext context,
  DisplayCurrency selected,
) {
  return showDialog<DisplayCurrency>(
    context: context,
    builder: (context) {
      final strings = S.of(context);
      return SimpleDialog(
        title: Text(strings.displayCurrency),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(strings.displayCurrencyExplanation),
          ),
          for (final currency in DisplayCurrency.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, currency),
              child: Semantics(
                selected: currency == selected,
                child: Row(
                  children: [
                    Expanded(child: Text(_label(strings, currency))),
                    if (currency == selected) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

String _label(S strings, DisplayCurrency currency) {
  final name = switch (currency) {
    DisplayCurrency.none => strings.noDisplayCurrency,
    DisplayCurrency.aud => strings.currencyAustralianDollar,
    DisplayCurrency.cad => strings.currencyCanadianDollar,
    DisplayCurrency.chf => strings.currencySwissFranc,
    DisplayCurrency.eur => strings.currencyEuro,
    DisplayCurrency.gbp => strings.currencyBritishPound,
    DisplayCurrency.ron => strings.currencyRomanianLeu,
    DisplayCurrency.usd => strings.currencyUsDollar,
  };
  final code = currency.code;
  return code == null ? name : strings.currencyOption(name, code);
}
