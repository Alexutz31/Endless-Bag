import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'expenses/accounts_page.dart';
import 'expenses/categories_page.dart';
import 'expenses/expense_amount.dart';
import 'expenses/expense_backup.dart';
import 'expenses/expense_category_labels.dart';
import 'expenses/expense_entry_page.dart';
import 'expenses/expense_store.dart';
import 'expenses/income_page.dart';
import 'expenses/ledger_style.dart';
import 'expenses/local_day_refresh.dart';
import 'expenses/monthly_overview_page.dart';
import 'expenses/recurring_expenses_page.dart';
import 'generated/l10n.dart';
import 'settings/app_language.dart';
import 'settings/app_language_preferences.dart';
import 'settings/currency_preferences.dart';
import 'settings/display_currency.dart';
import 'settings/settings_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.store = const SqliteExpenseStore()});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final preferences = store;
    return CurrencyPreferences(
      store: preferences is CurrencyPreferenceStore
          ? preferences as CurrencyPreferenceStore
          : null,
      child: AppLanguagePreferences(
        store: preferences is AppLanguageStore
            ? preferences as AppLanguageStore
            : null,
        builder: (language) {
          final code = language.code;
          return MaterialApp(
            locale: code == null ? null : Locale(code),
            onGenerateTitle: (context) => S.of(context).appTitle,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            theme: ledgerTheme(Brightness.light),
            darkTheme: ledgerTheme(Brightness.dark),
            home: _TrackerPage(store: store),
          );
        },
      ),
    );
  }
}

class _TrackerPage extends StatefulWidget {
  const _TrackerPage({required this.store});

  final ExpenseStore store;

  @override
  State<_TrackerPage> createState() => _TrackerPageState();
}

enum _ExpenseAction { edit, delete }

class _TrackerPageState extends State<_TrackerPage> {
  final _search = TextEditingController();
  late Future<ExpenseLedger> _ledger;
  late Future<ExpenseOptions> _options;
  String _categoryFilter = '';
  int _accountFilter = 0;
  DateTimeRange? _dateRange;
  bool _deleting = false;
  late final LocalDayRefresh _dayRefresh;

  @override
  void initState() {
    super.initState();
    _loadLedger();
    _dayRefresh = LocalDayRefresh(_reloadLedger);
  }

  @override
  void dispose() {
    _dayRefresh.dispose();
    _search.dispose();
    super.dispose();
  }

  void _loadLedger() {
    _options = widget.store.loadOptions();
    _ledger = widget.store.loadLedger(options: _options).then((ledger) {
      final expenses = ledger.expenses.toList()
        ..sort((left, right) {
          final byDate = right.date.compareTo(left.date);
          if (byDate != 0) return byDate;
          return (right.id ?? 0).compareTo(left.id ?? 0);
        });
      return (expenses: expenses, options: ledger.options);
    });
  }

  void _reloadLedger() => setState(_loadLedger);

  Future<void> _openExpenseForm(
    ExpenseOptions options, [
    Expense? expense,
  ]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExpenseEntryPage(
          store: widget.store,
          options: options,
          expense: expense,
          initialAccountId: _accountFilter,
        ),
      ),
    );
    if (mounted && saved == true) {
      _reloadLedger();
    }
  }

  void _openMonthlyOverview() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MonthlyOverviewPage(store: widget.store),
      ),
    );
  }

  Future<void> _openSettings() async {
    final store = widget.store;
    final restored = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          backups: store is LedgerBackupStore
              ? store as LedgerBackupStore
              : null,
          csvStore: store is LedgerCsvStore ? store as LedgerCsvStore : null,
        ),
      ),
    );
    if (!mounted || restored != true) return;

    setState(() {
      _categoryFilter = '';
      _accountFilter = 0;
      _dateRange = null;
      _search.clear();
      _loadLedger();
    });
    final strings = S.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.backupRestored)));
  }

  Future<void> _openAccounts() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => AccountsPage(store: widget.store)),
    );
    if (mounted) _reloadLedger();
  }

  Future<void> _openRecurringExpenses() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecurringExpensesPage(store: widget.store),
      ),
    );
    if (mounted) _reloadLedger();
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => CategoriesPage(store: widget.store)),
    );
    if (mounted) _reloadLedger();
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
    );
    if (mounted && range != null) setState(() => _dateRange = range);
  }

  Future<void> _deleteExpense(int id) async {
    if (_deleting) return;
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deleteExpenseTitle),
        content: Text(strings.deleteExpenseMessage),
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
      await widget.store.delete(id);
      if (mounted) _reloadLedger();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).expenseDeleteError)));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final strings = S.of(context);
    final amountFormat = CurrencyDisplay.formatOf(context);
    final compactActions =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(370) + kMinInteractiveDimension;
    return Scaffold(
      appBar: AppBar(
        title: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              if (constraints.maxWidth >= 100) ...[
                const LedgerBadge.brand(),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(strings.appTitle, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: strings.recurringExpenses,
            onPressed: _deleting ? null : _openRecurringExpenses,
            icon: const Icon(Icons.repeat),
          ),
          IconButton(
            tooltip: strings.manageCategories,
            onPressed: _deleting ? null : _openCategories,
            icon: const Icon(Icons.category_outlined),
          ),
          IconButton(
            tooltip: strings.accounts,
            onPressed: _deleting ? null : _openAccounts,
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          Tooltip(
            message: strings.settings,
            excludeFromSemantics: true,
            child: IconButton(
              onPressed: _deleting ? null : _openSettings,
              icon: Icon(
                Icons.settings_outlined,
                semanticLabel: strings.settings,
              ),
            ),
          ),
          if (compactActions)
            IconButton(
              tooltip: strings.thisMonth,
              onPressed: _deleting ? null : _openMonthlyOverview,
              icon: const Icon(Icons.calendar_month_outlined),
            )
          else
            TextButton.icon(
              onPressed: _deleting ? null : _openMonthlyOverview,
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: Text(strings.thisMonth),
            ),
        ],
      ),
      bottomNavigationBar: FutureBuilder<ExpenseOptions>(
        future: _options,
        builder: (context, snapshot) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _deleting || !snapshot.hasData
                            ? null
                            : () => _openExpenseForm(snapshot.requireData),
                        icon: const Icon(Icons.add),
                        label: Text(strings.addExpense),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: strings.income,
                      onPressed: _deleting
                          ? null
                          : () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => IncomePage(store: widget.store),
                              ),
                            ),
                      icon: const Icon(Icons.savings_outlined),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<ExpenseLedger>(
        future: _ledger,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reloadLedger,
                child: Text(strings.expenseLoadError),
              ),
            );
          }
          final ledger = snapshot.requireData;
          final accounts = {
            for (final account in ledger.options.accounts) account.id: account,
          };
          final categories = ledger.options.categories;
          final categoryLabels = expenseCategoryLabels(strings, categories);
          final categoryParents = {
            for (final category in categories) category.id: category.parentId,
          };
          final expenses = ledger.expenses;
          final filters = {
            '': strings.allCategories,
            ...categoryLabels,
            for (final expense in expenses)
              expense.category:
                  categoryLabels[expense.category] ?? expense.category,
          };
          // Keep the selection available when editing or deleting its last row.
          if (_categoryFilter.isNotEmpty) {
            filters.putIfAbsent(_categoryFilter, () => _categoryFilter);
          }
          final total = expenses
              .where((expense) => accounts[expense.accountId]!.includedInTotals)
              .fold(0, (sum, expense) => sum + expense.amountInCents);
          final dateRange = _dateRange;
          final search = _search.text.trim().toLowerCase();
          final searchAmount = parsePositiveAmount(search);
          final visibleExpenses = expenses.where((expense) {
            if (dateRange != null) {
              final date = DateUtils.dateOnly(expense.date);
              if (date.isBefore(dateRange.start) ||
                  date.isAfter(dateRange.end)) {
                return false;
              }
            }
            return (_categoryFilter.isEmpty ||
                    expense.category == _categoryFilter ||
                    categoryParents[expense.category] == _categoryFilter) &&
                (_accountFilter == 0 || expense.accountId == _accountFilter) &&
                (search.isEmpty ||
                    expense.amountInCents == searchAmount ||
                    expense.note.toLowerCase().contains(search));
          }).toList();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                itemCount:
                    1 + (visibleExpenses.isEmpty ? 1 : visibleExpenses.length),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LedgerTotal(
                            label: strings.totalSpending,
                            amount: amountFormat.format(total),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            strings.expenseHistory,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _search,
                            textInputAction: TextInputAction.search,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: strings.searchExpenseHistory,
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : Tooltip(
                                      message: strings.clearExpenseSearch,
                                      excludeFromSemantics: true,
                                      child: IconButton(
                                        onPressed: () =>
                                            setState(_search.clear),
                                        icon: Icon(
                                          Icons.clear,
                                          semanticLabel:
                                              strings.clearExpenseSearch,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _categoryFilter,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: strings.filterByCategory,
                            ),
                            items: [
                              for (final filter in filters.entries)
                                DropdownMenuItem(
                                  value: filter.key,
                                  child: Text(filter.value),
                                ),
                            ],
                            onChanged: (value) => setState(() {
                              _categoryFilter = value ?? '';
                            }),
                          ),
                          if (accounts.length > 1) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int>(
                              value: _accountFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: strings.filterByAccount,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 0,
                                  child: Text(strings.allAccounts),
                                ),
                                for (final account in ledger.options.accounts)
                                  DropdownMenuItem(
                                    value: account.id,
                                    child: Text(
                                      account.name ?? strings.defaultAccount,
                                    ),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _accountFilter = value ?? 0),
                            ),
                          ],
                          const SizedBox(height: 12),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.date_range_outlined),
                            title: Text(strings.filterByDateRange),
                            subtitle: Text(
                              dateRange == null
                                  ? strings.allDates
                                  : strings.historyDateRange(
                                      localizations.formatShortDate(
                                        dateRange.start,
                                      ),
                                      localizations.formatShortDate(
                                        dateRange.end,
                                      ),
                                    ),
                            ),
                            onTap: _pickDateRange,
                            trailing: dateRange == null
                                ? null
                                : IconButton(
                                    tooltip: strings.clearDateRange,
                                    onPressed: () =>
                                        setState(() => _dateRange = null),
                                    icon: const Icon(Icons.clear),
                                  ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (visibleExpenses.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.receipt_long_outlined, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              _categoryFilter.isEmpty &&
                                      _accountFilter == 0 &&
                                      dateRange == null &&
                                      search.isEmpty
                                  ? strings.noExpenses
                                  : strings.noMatchingExpenses,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final expense = visibleExpenses[index - 1];
                  final id = expense.id;
                  return Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: LedgerBadge.category(expense.category),
                        onTap: id == null || _deleting
                            ? null
                            : () => _openExpenseForm(ledger.options, expense),
                        title: LedgerRowTitle(
                          label:
                              categoryLabels[expense.category] ??
                              expense.category,
                          amount: amountFormat.format(expense.amountInCents),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(localizations.formatMediumDate(expense.date)),
                            if (accounts.length > 1)
                              Text(
                                accounts[expense.accountId]!.name ??
                                    strings.defaultAccount,
                              ),
                            if (expense.note.isNotEmpty) Text(expense.note),
                          ],
                        ),
                        trailing: id == null
                            ? null
                            : PopupMenuButton<_ExpenseAction>(
                                tooltip: strings.expenseActions,
                                icon: Icon(
                                  Icons.more_vert,
                                  semanticLabel: strings.expenseActions,
                                ),
                                enabled: !_deleting,
                                onSelected: (action) {
                                  switch (action) {
                                    case _ExpenseAction.edit:
                                      _openExpenseForm(ledger.options, expense);
                                    case _ExpenseAction.delete:
                                      _deleteExpense(id);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: _ExpenseAction.edit,
                                    child: Text(strings.editExpense),
                                  ),
                                  PopupMenuItem(
                                    value: _ExpenseAction.delete,
                                    child: Text(strings.deleteExpense),
                                  ),
                                ],
                              ),
                      ),
                      const Divider(height: 1),
                    ],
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
