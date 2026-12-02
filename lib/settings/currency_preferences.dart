import 'package:flutter/widgets.dart';

import '../expenses/expense_amount.dart';
import 'display_currency.dart';

class CurrencyPreferences extends StatefulWidget {
  const CurrencyPreferences({
    super.key,
    required this.store,
    required this.child,
  });

  final CurrencyPreferenceStore? store;
  final Widget child;

  @override
  State<CurrencyPreferences> createState() => _CurrencyPreferencesState();
}

class _CurrencyPreferencesState extends State<CurrencyPreferences> {
  late Future<DisplayCurrency>? _currency = widget.store?.loadDisplayCurrency();

  @override
  void didUpdateWidget(CurrencyPreferences oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      _currency = widget.store?.loadDisplayCurrency();
    }
  }

  Future<void> _save(DisplayCurrency currency) async {
    final store = widget.store;
    if (store == null) return;
    await store.saveDisplayCurrency(currency);
    if (mounted && widget.store == store) {
      setState(() {
        _currency = Future.value(currency);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DisplayCurrency>(
      key: ObjectKey(widget.store),
      future: _currency,
      builder: (context, snapshot) => CurrencyDisplay(
        currency: snapshot.data ?? DisplayCurrency.none,
        onChanged: widget.store == null ? null : _save,
        child: widget.child,
      ),
    );
  }
}

class CurrencyDisplay extends InheritedWidget {
  const CurrencyDisplay({
    super.key,
    required this.currency,
    required this.onChanged,
    required super.child,
  });

  final DisplayCurrency currency;
  final Future<void> Function(DisplayCurrency)? onChanged;

  static CurrencyDisplay? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CurrencyDisplay>();

  static String? codeOf(BuildContext context) =>
      maybeOf(context)?.currency.code;

  static ExpenseAmountFormat formatOf(BuildContext context) =>
      ExpenseAmountFormat(
        Localizations.localeOf(context).toLanguageTag(),
        currencyCode: codeOf(context),
      );

  @override
  bool updateShouldNotify(CurrencyDisplay oldWidget) =>
      currency != oldWidget.currency || onChanged != oldWidget.onChanged;
}
