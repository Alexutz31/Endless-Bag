import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../settings/currency_preferences.dart';
import 'expense_amount.dart';
import 'expense_store.dart';
import 'ledger_style.dart';

class IncomePage extends StatefulWidget {
  const IncomePage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  late Future<List<IncomeEntry>> _entries = widget.store.loadIncome();
  bool _deleting = false;

  void _reload() {
    final entries = widget.store.loadIncome();
    setState(() {
      _entries = entries;
    });
  }

  Future<void> _edit([IncomeEntry? entry]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _IncomeDialog(store: widget.store, entry: entry),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _delete(int id) async {
    if (_deleting) return;
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deleteIncome),
        content: Text(strings.deleteIncomeMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.confirmDelete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await widget.store.deleteIncome(id);
      if (mounted) _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.incomeDeleteError)));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final format = CurrencyDisplay.formatOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.income),
        actions: [
          IconButton(
            tooltip: strings.addIncome,
            onPressed: _deleting ? null : _edit,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: FutureBuilder<List<IncomeEntry>>(
        future: _entries,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: Text(strings.incomeLoadError),
              ),
            );
          }
          final entries = snapshot.requireData;
          final total = entries.fold(
            0,
            (sum, entry) => sum + entry.amountInCents,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: 1 + (entries.isEmpty ? 1 : entries.length),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return LedgerTotal(
                      label: strings.totalIncome,
                      amount: format.format(total),
                    );
                  }
                  if (entries.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        strings.noIncome,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final entry = entries[index - 1];
                  final id = entry.id!;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: LedgerRowTitle(
                      label: localizations.formatMediumDate(entry.date),
                      amount: format.format(entry.amountInCents),
                    ),
                    subtitle: entry.note.isEmpty ? null : Text(entry.note),
                    onTap: _deleting ? null : () => _edit(entry),
                    trailing: IconButton(
                      tooltip: strings.deleteIncome,
                      onPressed: _deleting ? null : () => _delete(id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IncomeDialog extends StatefulWidget {
  const _IncomeDialog({required this.store, required this.entry});

  final ExpenseStore store;
  final IncomeEntry? entry;

  @override
  State<_IncomeDialog> createState() => _IncomeDialogState();
}

class _IncomeDialogState extends State<_IncomeDialog> {
  final _form = GlobalKey<FormState>();
  late DateTime _date =
      widget.entry?.date ?? DateUtils.dateOnly(DateTime.now());
  late int _amount;
  late String _note;
  bool _saving = false;
  bool _failed = false;

  Future<void> _pickDate() async {
    final lastDate = DateTime(DateTime.now().year + 10, 12, 31);
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: _date.isAfter(lastDate) ? _date : lastDate,
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.store.saveIncome(
        IncomeEntry(
          id: widget.entry?.id,
          amountInCents: _amount,
          date: _date,
          note: _note,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final entry = widget.entry;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(entry == null ? strings.addIncome : strings.editIncome),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: entry == null
                    ? ''
                    : ExpenseAmountFormat(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(entry.amountInCents),
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.amount,
                  suffixText: CurrencyDisplay.codeOf(context),
                ),
                validator: (value) => parsePositiveAmount(value ?? '') == null
                    ? strings.invalidAmount
                    : null,
                onSaved: (value) => _amount = parsePositiveAmount(value!)!,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(strings.expenseDate),
                subtitle: Text(localizations.formatMediumDate(_date)),
                onTap: _saving ? null : _pickDate,
              ),
              TextFormField(
                initialValue: entry?.note,
                enabled: !_saving,
                decoration: InputDecoration(labelText: strings.optionalNote),
                onSaved: (value) => _note = (value ?? '').trim(),
              ),
              if (_failed)
                Text(
                  strings.incomeSaveError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(localizations.cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? strings.saving : strings.saveIncome),
          ),
        ],
      ),
    );
  }
}
