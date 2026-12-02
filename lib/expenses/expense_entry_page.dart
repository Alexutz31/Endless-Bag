import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../settings/currency_preferences.dart';
import 'expense_amount.dart';
import 'expense_category_labels.dart';
import 'expense_recurrence.dart';
import 'expense_store.dart';
import 'ledger_style.dart';

class ExpenseEntryPage extends StatefulWidget {
  const ExpenseEntryPage({
    super.key,
    required this.store,
    required this.options,
    required this.initialAccountId,
    Expense? expense,
  }) : _expense = expense,
       isRecurring = false,
       rule = null;

  const ExpenseEntryPage.recurring({
    super.key,
    required this.store,
    required this.options,
    this.rule,
  }) : _expense = null,
       isRecurring = true,
       initialAccountId = 0;

  final ExpenseStore store;
  final Expense? _expense;
  final bool isRecurring;
  final RecurringExpense? rule;
  Expense? get expense => rule?.expense ?? _expense;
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
  late ExpenseFrequency _frequency;
  bool _initialized = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final expense = widget.expense;
    _frequency = widget.rule?.frequency ?? ExpenseFrequency.monthly;
    _accountId =
        expense?.accountId ??
        (widget.initialAccountId == 0
            ? ExpenseAccount.defaultId
            : widget.initialAccountId);
    if (expense == null) return;
    _amount.text = ExpenseAmountFormat(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(expense.amountInCents);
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
    final today = DateUtils.dateOnly(DateTime.now());
    final first = widget.isRecurring ? today : DateTime(1900);
    final initial = _date.isBefore(first) ? first : _date;
    final last = DateTime(today.year + 10, 12, 31);
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (widget.isRecurring &&
        widget.rule == null &&
        _date.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).recurringStartInPast)),
      );
      return;
    }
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
      if (widget.isRecurring) {
        await widget.store.saveRecurringExpense(
          RecurringExpense(
            id: widget.rule?.id,
            expense: expense,
            frequency: _frequency,
          ),
        );
      } else {
        final id = widget.expense?.id;
        if (id == null) {
          await widget.store.add(expense);
        } else {
          await widget.store.update(id, expense);
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isRecurring
                ? S.of(context).recurringSaveError
                : S.of(context).expenseSaveError,
          ),
        ),
      );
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
    final title = widget.isRecurring
        ? (widget.rule == null
              ? strings.addRecurringExpense
              : strings.editRecurringExpense)
        : (widget.expense == null ? strings.addExpense : strings.editExpense);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title), automaticallyImplyLeading: !_saving),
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
                                  suffixText: CurrencyDisplay.codeOf(context),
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
                            if (widget.isRecurring) ...[
                              DropdownButtonFormField<ExpenseFrequency>(
                                value: _frequency,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: strings.recurringFrequency,
                                ),
                                items: [
                                  for (final frequency
                                      in ExpenseFrequency.values)
                                    DropdownMenuItem(
                                      value: frequency,
                                      child: Text(
                                        expenseFrequencyLabel(
                                          strings,
                                          frequency,
                                        ),
                                      ),
                                    ),
                                ],
                                onChanged: _saving
                                    ? null
                                    : (frequency) => _frequency = frequency!,
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (widget.rule == null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.calendar_today_outlined,
                                ),
                                title: Text(
                                  widget.isRecurring
                                      ? strings.recurringStartDate
                                      : strings.expenseDate,
                                ),
                                subtitle: Text(
                                  localizations.formatMediumDate(_date),
                                ),
                                onTap: _saving ? null : _pickDate,
                              )
                            else
                              Text(strings.recurringEditsApplyNext),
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
                          _saving
                              ? strings.saving
                              : widget.isRecurring
                              ? strings.saveRecurringExpense
                              : strings.saveExpense,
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

String expenseFrequencyLabel(S strings, ExpenseFrequency frequency) =>
    switch (frequency) {
      ExpenseFrequency.weekly => strings.recurringWeekly,
      ExpenseFrequency.monthly => strings.recurringMonthly,
      ExpenseFrequency.yearly => strings.recurringYearly,
    };
