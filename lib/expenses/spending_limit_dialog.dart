import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../settings/currency_preferences.dart';
import 'expense_amount.dart';

class SpendingLimitDialog extends StatefulWidget {
  const SpendingLimitDialog({
    super.key,
    required this.title,
    required this.currentBudget,
    required this.save,
    required this.saveError,
  });

  final String title;
  final String saveError;
  final int? currentBudget;
  final Future<void> Function(int?) save;

  @override
  State<SpendingLimitDialog> createState() => _SpendingLimitDialogState();
}

class _SpendingLimitDialogState extends State<SpendingLimitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  bool _initialized = false;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final budget = widget.currentBudget;
    if (budget != null) {
      _amount.text = ExpenseAmountFormat(
        Localizations.localeOf(context).toLanguageTag(),
      ).format(budget);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(int? amountInCents) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.save(amountInCents);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                autofocus: true,
                enabled: !_saving,
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.monthlyLimit,
                  suffixText: CurrencyDisplay.codeOf(context),
                ),
                validator: (value) => parsePositiveAmount(value ?? '') == null
                    ? strings.invalidAmount
                    : null,
              ),
              if (_saveFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    widget.saveError,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          if (widget.currentBudget != null)
            TextButton(
              onPressed: _saving ? null : () => _save(null),
              child: Text(strings.clearBudget),
            ),
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _saving
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      _save(parsePositiveAmount(_amount.text)!);
                    }
                  },
            child: Text(_saving ? strings.saving : strings.saveBudget),
          ),
        ],
      ),
    );
  }
}
