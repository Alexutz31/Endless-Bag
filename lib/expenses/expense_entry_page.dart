import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';

class ExpenseEntryPage extends StatefulWidget {
  const ExpenseEntryPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<ExpenseEntryPage> createState() => _ExpenseEntryPageState();
}

class _ExpenseEntryPageState extends State<ExpenseEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  String? _category;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? _parseAmount() {
    final match = RegExp(
      r'^(\d{0,12})(?:[.,](\d{1,2}))?$',
    ).firstMatch(_amount.text.trim());
    if (match == null) return null;
    final whole = int.tryParse(match[1]!) ?? 0;
    final fraction = int.parse((match[2] ?? '').padRight(2, '0'));
    return whole * 100 + fraction;
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final expense = Expense(
      amountInCents: _parseAmount()!,
      category: _category!,
      date: _date,
      note: _note.text.trim(),
    );

    setState(() => _saving = true);
    try {
      await widget.store.add(expense);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).expenseSaveError)));
      return;
    }
    if (mounted) Navigator.of(context).pop(expense);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final strings = S.of(context);
    final categoryLabels = expenseCategoryLabels(strings);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.addExpense),
          automaticallyImplyLeading: !_saving,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            TextFormField(
                              autofocus: true,
                              controller: _amount,
                              enabled: !_saving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: strings.amount,
                              ),
                              validator: (_) => (_parseAmount() ?? 0) > 0
                                  ? null
                                  : strings.invalidAmount,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: strings.category,
                              ),
                              items: [
                                for (final category in categoryLabels.entries)
                                  DropdownMenuItem(
                                    value: category.key,
                                    child: Text(category.value),
                                  ),
                              ],
                              onChanged: _saving
                                  ? null
                                  : (value) => _category = value,
                              validator: (value) => value == null
                                  ? strings.categoryRequired
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.calendar_today_outlined,
                              ),
                              title: Text(strings.expenseDate),
                              subtitle: Text(
                                localizations.formatMediumDate(_date),
                              ),
                              onTap: _saving ? null : _pickDate,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _note,
                              enabled: !_saving,
                              decoration: InputDecoration(
                                labelText: strings.optionalNote,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(
                          _saving ? strings.saving : strings.saveExpense,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
