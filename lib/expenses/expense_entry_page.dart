import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';
import 'ledger_style.dart';

class ExpenseEntryPage extends StatefulWidget {
  const ExpenseEntryPage({
    super.key,
    required this.store,
    required this.options,
    required this.initialAccountId,
    this.expense,
  });

  final ExpenseStore store;
  final Expense? expense;
  final ExpenseOptions options;
  final int initialAccountId;

  @override
  State<ExpenseEntryPage> createState() => _ExpenseEntryPageState();
}

class _ExpenseEntryPageState extends State<ExpenseEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  String? _category;
  late int _accountId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _accountId =
        expense?.accountId ??
        (widget.initialAccountId == 0
            ? ExpenseAccount.defaultId
            : widget.initialAccountId);
    if (expense == null) return;
    _amount.text = ExpenseAmountFormat('en').format(expense.amountInCents);
    _note.text = expense.note;
    _date = expense.date;
    _category = expense.category;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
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
      amountInCents: parsePositiveAmount(_amount.text)!,
      category: _category!,
      accountId: _accountId,
      date: _date,
      note: _note.text.trim(),
    );

    setState(() => _saving = true);
    try {
      final id = widget.expense?.id;
      if (id == null) {
        await widget.store.add(expense);
      } else {
        await widget.store.update(id, expense);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).expenseSaveError)));
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final strings = S.of(context);
    final categoryLabels = expenseCategoryLabels(
      strings,
      widget.options.categories,
    );
    final savedCategory = widget.expense?.category;
    if (savedCategory != null) {
      categoryLabels.putIfAbsent(savedCategory, () => savedCategory);
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.expense == null ? strings.addExpense : strings.editExpense,
          ),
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
                            LedgerPanel(
                              child: TextFormField(
                                autofocus: widget.expense == null,
                                controller: _amount,
                                enabled: !_saving,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: strings.amount,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                  hintText: ExpenseAmountFormat(
                                    Localizations.localeOf(
                                      context,
                                    ).toLanguageTag(),
                                  ).format(0),
                                ),
                                style: ledgerNumberStyle.copyWith(
                                  fontFamily: 'serif',
                                  fontSize: 32,
                                ),
                                validator: (_) =>
                                    parsePositiveAmount(_amount.text) != null
                                    ? null
                                    : strings.invalidAmount,
                              ),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _category,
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
                            if (widget.options.accounts.length > 1) ...[
                              DropdownButtonFormField<int>(
                                value: _accountId,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: strings.account,
                                ),
                                items: [
                                  for (final account in widget.options.accounts)
                                    DropdownMenuItem(
                                      value: account.id,
                                      child: Text(
                                        account.name ?? strings.defaultAccount,
                                      ),
                                    ),
                                ],
                                onChanged: _saving
                                    ? null
                                    : (value) => _accountId = value!,
                              ),
                              const SizedBox(height: 12),
                            ],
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
                                prefixIcon: const Icon(Icons.notes_outlined),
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
