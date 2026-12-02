import 'dart:async';

import 'package:endless_bag/expenses/expense_recurrence.dart';
import 'package:endless_bag/expenses/expense_store.dart';
import 'package:endless_bag/generated/l10n.dart';
import 'package:endless_bag/main.dart';
import 'package:endless_bag/settings/app_language.dart';
import 'package:endless_bag/settings/display_currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestStore implements ExpenseStore {
  final expenses = <Expense>[];
  final rules = <RecurringExpense>[];

  @override
  Future<List<RecurringExpense>> loadRecurringExpenses() async =>
      List.of(rules);

  @override
  Future<void> saveRecurringExpense(RecurringExpense rule) async {
    final id = rule.id;
    if (id == null) {
      rules.add(
        RecurringExpense(
          id: rules.isEmpty ? 1 : rules.last.id! + 1,
          expense: rule.expense,
          frequency: rule.frequency,
        ),
      );
    } else {
      rules[rules.indexWhere((current) => current.id == id)] = rule;
    }
  }

  @override
  Future<void> stopRecurringExpense(int id) async {
    rules.removeWhere((rule) => rule.id == id);
  }

  final income = <IncomeEntry>[];
  bool failNextIncomeLoad = false;

  @override
  Future<List<IncomeEntry>> loadIncome() async {
    if (failNextIncomeLoad) {
      failNextIncomeLoad = false;
      throw StateError('Income read failed');
    }
    return List.of(income);
  }

  @override
  Future<void> saveIncome(IncomeEntry entry) async {
    final saved = IncomeEntry(
      id: entry.id ?? income.length + 1,
      amountInCents: entry.amountInCents,
      date: entry.date,
      note: entry.note,
    );
    final index = income.indexWhere((entry) => entry.id == saved.id);
    if (index == -1) {
      income.add(saved);
    } else {
      income[index] = saved;
    }
  }

  @override
  Future<void> deleteIncome(int id) async {
    income.removeWhere((entry) => entry.id == id);
  }

  final accounts = [const ExpenseAccount(ExpenseAccount.defaultId, null, true)];
  final categories = [...ExpenseCategory.defaults];
  var _nextCategory = 1;

  @override
  Future<List<ExpenseCategory>> loadCategories() async {
    final ids = {
      for (final expense in expenses) expense.category,
      ...categoryBudgets.keys,
    }..removeAll(categories.map((category) => category.id));
    return [...categories, for (final id in ids) ExpenseCategory(id)];
  }

  @override
  Future<void> addCategory(String name, {String? parentId}) async {
    categories.add(
      ExpenseCategory(
        'custom:${_nextCategory++}',
        name: name,
        parentId: parentId,
      ),
    );
  }

  @override
  Future<void> renameCategory(String id, String name) async {
    final index = categories.indexWhere((category) => category.id == id);
    categories[index] = ExpenseCategory(
      id,
      name: name,
      parentId: categories[index].parentId,
    );
  }

  @override
  Future<List<ExpenseAccount>> loadAccounts() async => List.of(accounts);

  @override
  Future<void> saveAccount(
    String? name,
    bool includedInTotals, {
    int? id,
  }) async {
    if (id == null) {
      accounts.add(
        ExpenseAccount(accounts.last.id + 1, name, includedInTotals),
      );
    } else {
      accounts[accounts.indexWhere((account) => account.id == id)] =
          ExpenseAccount(id, name, includedInTotals);
    }
  }

  Completer<void>? expenseLoadGate;
  int? monthlyBudget;
  final categoryBudgets = <String, int>{};
  bool failNextBudgetLoad = false;
  bool failNextLoad = false;
  bool failNextSave = false;
  bool failNextDelete = false;

  @override
  Future<int?> loadMonthlyBudget() async {
    if (failNextBudgetLoad) {
      failNextBudgetLoad = false;
      throw StateError('Budget read failed');
    }
    return monthlyBudget;
  }

  @override
  Future<void> saveMonthlyBudget(int? amountInCents) async {
    monthlyBudget = amountInCents;
  }

  @override
  Future<Map<String, int>> loadCategoryBudgets() async =>
      Map.of(categoryBudgets);

  @override
  Future<void> saveCategoryBudget(String category, int? amountInCents) async {
    if (amountInCents == null) {
      categoryBudgets.remove(category);
    } else {
      categoryBudgets[category] = amountInCents;
    }
  }

  @override
  Future<List<Expense>> load() async {
    await expenseLoadGate?.future;
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('Read failed');
    }
    return List.of(expenses);
  }

  @override
  Future<void> add(Expense expense) async {
    if (failNextSave) {
      failNextSave = false;
      throw StateError('Write failed');
    }
    expenses.insert(0, expense);
  }

  @override
  Future<void> update(int id, Expense expense) async {
    final index = expenses.indexWhere((entry) => entry.id == id);
    expenses[index] = Expense(
      id: id,
      accountId: expense.accountId,
      amountInCents: expense.amountInCents,
      category: expense.category,
      date: expense.date,
      note: expense.note,
    );
  }

  @override
  Future<void> delete(int id) async {
    if (failNextDelete) {
      failNextDelete = false;
      throw StateError('Delete failed');
    }
    expenses.removeWhere((expense) => expense.id == id);
  }
}

class _LanguageTestStore extends _TestStore implements AppLanguageStore {
  AppLanguage language = AppLanguage.device;
  Completer<AppLanguage>? languageLoadGate;

  @override
  Future<AppLanguage> loadAppLanguage() async =>
      languageLoadGate?.future ?? Future.value(language);

  @override
  Future<void> saveAppLanguage(AppLanguage selected) async {
    language = selected;
  }
}

class _CurrencyTestStore extends _TestStore implements CurrencyPreferenceStore {
  DisplayCurrency currency = DisplayCurrency.none;
  final currencySaveGate = Completer<void>();

  @override
  Future<DisplayCurrency> loadDisplayCurrency() async => currency;

  @override
  Future<void> saveDisplayCurrency(DisplayCurrency selected) async {
    await currencySaveGate.future;
    currency = selected;
  }
}

Future<void> _openForm(WidgetTester tester, _TestStore store) async {
  await tester.pumpWidget(MyApp(store: store));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add expense'));
  await tester.pumpAndSettle();
}

void main() {
  test('recurrence anchors short months, leap days and calendar weeks', () {
    final monthly = ExpenseFrequency.monthly;
    expect(monthly.occurrence(DateTime(2025, 1, 31), 0), DateTime(2025, 1, 31));
    expect(monthly.occurrence(DateTime(2025, 1, 31), 1), DateTime(2025, 2, 28));
    expect(monthly.occurrence(DateTime(2025, 1, 31), 2), DateTime(2025, 3, 31));
    expect(
      ExpenseFrequency.yearly.occurrence(DateTime(2024, 2, 29), 1),
      DateTime(2025, 2, 28),
    );
    expect(
      ExpenseFrequency.yearly.occurrence(DateTime(2024, 2, 29), 4),
      DateTime(2028, 2, 29),
    );
    expect(
      ExpenseFrequency.weekly.occurrence(DateTime(2025, 12, 29), 1),
      DateTime(2026, 1, 5),
    );
  });

  testWidgets('creates, edits and stops a recurring expense', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final store = _TestStore();
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Recurring expenses'));
    await tester.pumpAndSettle();
    expect(find.text('No recurring expenses yet'), findsOneWidget);

    await tester.tap(find.text('Add recurring expense'));
    await tester.pumpAndSettle();
    final amount = find.widgetWithText(TextFormField, 'Amount');
    await tester.enterText(amount, '25.50');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<ExpenseFrequency>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    final rule = store.rules.single;
    expect(rule.expense.amountInCents, 2550);
    expect(rule.expense.category, 'Transport');
    expect(rule.frequency, ExpenseFrequency.weekly);

    final start = rule.expense.date;
    final next = DateTime(start.year, start.month, start.day + 7);
    store.rules[0] = RecurringExpense(
      id: rule.id,
      frequency: rule.frequency,
      expense: Expense(
        amountInCents: rule.expense.amountInCents,
        category: rule.expense.category,
        date: next,
        note: rule.expense.note,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Transport'));
    final nextLabel = S
        .of(context)
        .recurringNextOn(
          MaterialLocalizations.of(context).formatMediumDate(next),
        );
    expect(find.text(nextLabel), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Edit recurring expense'), findsOneWidget);
    await tester.enterText(amount, '30');
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    expect(store.rules.single.id, rule.id);
    expect(store.rules.single.expense.amountInCents, 3000);

    await tester.tap(find.byTooltip('Stop recurring expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop schedule'));
    await tester.pumpAndSettle();
    expect(store.rules, isEmpty);
    expect(find.text('No recurring expenses yet'), findsOneWidget);
  });

  testWidgets('records, edits and deletes income separately from spending', (
    tester,
  ) async {
    final store = _TestStore()
      ..expenses.add(
        Expense(
          id: 1,
          amountInCents: 900,
          category: 'Transport',
          date: DateTime.now(),
          note: '',
        ),
      );
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Income'));
    await tester.pumpAndSettle();
    expect(find.text('No income recorded yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Add income'));
    await tester.pumpAndSettle();
    final amount = find.widgetWithText(TextFormField, 'Amount');
    await tester.enterText(amount, '0');
    await tester.tap(find.text('Save income'));
    await tester.pumpAndSettle();
    expect(store.income, isEmpty);
    expect(
      find.text('Enter a positive amount with up to two decimal places.'),
      findsOneWidget,
    );

    await tester.enterText(amount, '120,50');
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    final localizations = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    );
    await tester.tap(find.byTooltip(localizations.inputDateModeButtonLabel));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final date = DateTime(now.year, now.month);
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextFormField),
      ),
      localizations.formatCompactDate(date),
    );
    await tester.tap(find.text(localizations.okButtonLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save income'));
    await tester.pumpAndSettle();
    expect(store.income.single.date, date);
    expect(store.income.single.note, isEmpty);
    expect(find.text('120.50'), findsNWidgets(2));

    await tester.tap(find.text(localizations.formatMediumDate(date)));
    await tester.pumpAndSettle();
    expect(find.text('Edit income'), findsOneWidget);
    await tester.enterText(amount, '125.50');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Note (optional)'),
      ' Bonus ',
    );
    await tester.tap(find.text('Save income'));
    await tester.pumpAndSettle();
    expect(store.income.single.id, 1);
    expect(find.text('125.50'), findsNWidgets(2));
    expect(find.text('Bonus'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('9.00'), findsNWidgets(2));
    expect(find.text('125.50'), findsNothing);
    await _openMonthlyOverview(tester);
    expect(find.text('9.00'), findsNWidgets(2));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Income'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete income'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizations.cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(store.income, hasLength(1));
    await tester.tap(find.byTooltip('Delete income'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.income, isEmpty);
    expect(find.text('No income recorded yet'), findsOneWidget);
  });

  testWidgets('compares the selected and previous months by account', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final now = DateTime.now();
    final selected = DateTime(now.year, now.month);
    final previous = DateTime(now.year, now.month - 1);
    // Restored timestamps can be UTC while the selected months are local.
    final selectedUtc = DateTime.utc(now.year, now.month, 1, 0, 30);
    final previousUtc = DateTime.utc(now.year, now.month, 0, 23, 30);

    Expense entry(int cents, String category, int account, DateTime date) =>
        Expense(
          amountInCents: cents,
          category: category,
          accountId: account,
          date: date,
          note: '',
        );
    final store = _TestStore()
      ..accounts.addAll([
        const ExpenseAccount(2, 'Cash', true),
        const ExpenseAccount(3, 'Excluded', false),
      ])
      ..categories.add(
        const ExpenseCategory('rail', name: 'Rail', parentId: 'Transport'),
      )
      ..expenses.addAll([
        entry(800, 'Transport', 1, selectedUtc),
        entry(500, 'rail', 2, selected),
        entry(600, 'Shopping', 1, selected),
        entry(999000, 'Shopping', 3, selected),
        entry(300, 'Transport', 1, previous),
        entry(700, 'rail', 2, previous),
        entry(400, 'Bills', 2, previousUtc),
        entry(999000, 'Shopping', 3, previous),
      ])
      ..income.addAll([
        IncomeEntry(id: 1, amountInCents: 1875, date: selectedUtc, note: ''),
        IncomeEntry(id: 2, amountInCents: 2500, date: previousUtc, note: ''),
      ]);

    Future<void> openComparison() async {
      await tester.tap(find.text('Compare with previous month'));
      await tester.pumpAndSettle();
      expect(find.text('Month-to-month comparison'), findsOneWidget);
    }

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await _openMonthlyOverview(tester);
    await openComparison();
    expect(find.text('All accounts'), findsOneWidget);
    expect(find.text('+5.00'), findsOneWidget);
    expect(find.text('Expenses'), findsNWidgets(2));
    expect(find.text('19.00'), findsOneWidget);
    expect(find.text('14.00'), findsOneWidget);
    expect(find.text('Income'), findsNWidgets(2));
    expect(find.text('18.75'), findsOneWidget);
    expect(find.text('25.00'), findsOneWidget);
    expect(find.text('Income minus expenses'), findsNWidgets(2));
    expect(find.text('-0.25'), findsOneWidget);
    expect(find.text('11.00'), findsOneWidget);
    expect(
      find.text('Selected month 0.00 · Previous month 4.00'),
      findsOneWidget,
    );
    expect(find.text('-4.00'), findsOneWidget);
    expect(
      find.text('Selected month 13.00 · Previous month 10.00'),
      findsOneWidget,
    );
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Rail'), findsOneWidget);
    expect(
      find.text('Selected month 5.00 · Previous month 7.00'),
      findsOneWidget,
    );
    expect(find.text('-2.00'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash').last);
    await tester.pumpAndSettle();
    await openComparison();
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('-6.00'), findsOneWidget);
    expect(find.text('Income'), findsNothing);
    expect(find.text('Income minus expenses'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await openComparison();
    expect(find.text('+11.00'), findsOneWidget);
    expect(
      find.text('Selected month 7.00 · Previous month 0.00'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await openComparison();
    expect(find.text('No category spending in either month'), findsOneWidget);
    expect(find.text('0.00'), findsNWidgets(3));
  });

  testWidgets('keeps expense comparisons available if income fails', (
    tester,
  ) async {
    final store = _TestStore()..failNextIncomeLoad = true;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await _openMonthlyOverview(tester);
    await tester.tap(find.text('Compare with previous month'));
    await tester.pumpAndSettle();

    expect(find.text('Could not load income. Tap to retry.'), findsOneWidget);
    expect(find.text('Expenses'), findsNWidgets(2));
    expect(find.text('Income minus expenses'), findsNothing);

    await tester.tap(find.text('Could not load income. Tap to retry.'));
    await tester.pumpAndSettle();
    expect(find.text('Income minus expenses'), findsNWidgets(2));
  });

  testWidgets('groups spending by month and included account', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final past = DateTime(now.year, now.month - 1);
    Expense expense(int cents, String category, int account, DateTime date) =>
        Expense(
          amountInCents: cents,
          category: category,
          accountId: account,
          date: date,
          note: '',
        );

    final store = _TestStore()
      ..accounts.addAll([
        const ExpenseAccount(2, 'Cash', true),
        const ExpenseAccount(3, 'Excluded', false),
      ])
      ..categories.add(
        const ExpenseCategory('rail', name: 'Rail', parentId: 'Transport'),
      )
      ..expenses.addAll([
        expense(300, 'Transport', 1, month),
        expense(400, 'rail', 2, month),
        expense(500, 'rail', 3, month),
        expense(600, 'rail', 2, past),
      ]);

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await _openMonthlyOverview(tester);
    expect(find.text('7.00'), findsNWidgets(2));
    expect(find.text('Rail'), findsNothing);
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Direct spending'), findsOneWidget);
    expect(find.text('3.00'), findsOneWidget);
    expect(find.text('Rail'), findsOneWidget);
    expect(find.text('4.00'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    expect(find.text('Excluded'), findsNothing);
    await tester.tap(find.text('Cash').last);
    await tester.pumpAndSettle();
    expect(find.text('7.00'), findsNothing);
    expect(find.text('4.00'), findsNWidgets(3));
    expect(find.text('Monthly budget'), findsNothing);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('6.00'), findsNWidgets(3));
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('4.00'), findsNWidgets(3));

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All accounts').last);
    await tester.pumpAndSettle();
    expect(find.text('7.00'), findsNWidgets(2));
    expect(find.text('Monthly budget'), findsOneWidget);
  });

  testWidgets('creates categories and keeps expense and budget IDs on rename', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final store = _TestStore()
      ..categoryBudgets['Transport'] = 2000
      ..expenses.addAll([
        Expense(
          id: 1,
          amountInCents: 500,
          category: 'Transport',
          date: DateTime.now(),
          note: 'Existing bus expense',
        ),
        Expense(
          id: 2,
          amountInCents: 300,
          category: 'Food & drink',
          date: DateTime.now(),
          note: 'Reassign this expense',
        ),
      ]);
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();

    Future<void> openCategories() async {
      expect(find.byTooltip('Manage categories'), findsNothing);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage categories'));
      await tester.pumpAndSettle();
    }

    Future<void> closeCategories() async {
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    Future<void> saveName(String name) async {
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), name);
      await tester.tap(find.text('Save category'));
      await tester.pumpAndSettle();
    }

    await openCategories();
    await tester.tap(find.text('Add category'));
    await saveName(' transport ');
    expect(find.text('Use a different name in this group.'), findsOneWidget);
    await saveName('Trips › Rail');
    expect(find.text('Choose a name without the › symbol.'), findsOneWidget);
    await saveName('Trips');
    expect(find.text('Trips'), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await saveName('Getting around');
    await tester.tap(find.byTooltip('Add subcategory to Getting around'));
    await saveName('Rail');
    final childId = store.categories
        .singleWhere((category) => category.name == 'Rail')
        .id;
    await closeCategories();

    await tester.tap(find.text('Reassign this expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Getting around › Rail').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();

    await openCategories();
    await tester.tap(find.text('Rail'));
    await saveName('Trains');
    await closeCategories();
    expect(store.expenses.first.category, 'Transport');
    expect(store.expenses.last.category, childId);
    expect(find.text('Getting around › Trains'), findsWidgets);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(DropdownMenuItem<String>),
            matching: find.text('Getting around'),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Existing bus expense'), findsOneWidget);
    expect(find.text('Reassign this expense'), findsOneWidget);

    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Getting around'));
    await tester.pumpAndSettle();
    expect(find.text('Trains'), findsOneWidget);
    expect(find.text('Limit 20.00'), findsOneWidget);
  });

  testWidgets('combines search with all history filters', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    Expense expense(
      int id,
      int accountId,
      DateTime date,
      String note, [
      String category = 'Transport',
    ]) => Expense(
      id: id,
      accountId: accountId,
      amountInCents: 100,
      category: category,
      date: date,
      note: note,
    );

    final store = _TestStore()
      ..accounts.add(const ExpenseAccount(2, 'Travel', false))
      ..expenses.addAll([
        expense(1, 2, DateTime(2026, 11, 17), 'First day'),
        expense(2, 2, DateTime(2026, 11, 18, 23, 59), 'Last day'),
        expense(3, 2, DateTime(2026, 11, 19), 'Outside range'),
        expense(4, 1, DateTime(2026, 11, 18), 'Other account'),
        expense(
          5,
          2,
          DateTime(2026, 11, 17),
          'First day, different category',
          'Bills',
        ),
      ]);

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    final localizations = MaterialLocalizations.of(
      tester.element(find.text('Filter by date range')),
    );

    Future<void> selectRange(DateTime start, DateTime end) async {
      await tester.tap(find.text('Filter by date range'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(localizations.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(DateRangePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(
        fields.at(0),
        localizations.formatCompactDate(start),
      );
      await tester.enterText(
        fields.at(1),
        localizations.formatCompactDate(end),
      );
      await tester.tap(find.text(localizations.okButtonLabel));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(DropdownMenuItem<int>),
            matching: find.text('Travel'),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();

    await selectRange(DateTime(2026, 11, 20), DateTime(2026, 11, 21));
    expect(find.text('No expenses match these filters'), findsOneWidget);

    await selectRange(DateTime(2026, 11, 17), DateTime(2026, 11, 18));
    expect(find.text('First day'), findsOneWidget);
    expect(find.text('Last day'), findsOneWidget);
    expect(find.text('First day, different category'), findsNothing);
    final search = find.byType(TextField);
    await tester.enterText(search, '  FIRST DAY  ');
    await tester.pumpAndSettle();
    expect(find.text('First day'), findsOneWidget);
    expect(find.text('Last day'), findsNothing);
    expect(find.text('First day, different category'), findsNothing);

    await tester.enterText(search, '1,00');
    await tester.pumpAndSettle();
    expect(find.text('First day'), findsOneWidget);
    expect(find.text('Last day'), findsOneWidget);
    expect(find.text('Other account'), findsNothing);
    expect(find.text('Outside range'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('First day'), findsOneWidget);
    expect(find.text('Last day'), findsOneWidget);
    expect(find.text('First day, different category'), findsNothing);
    expect(find.text('Outside range'), findsNothing);
    expect(find.text('Other account'), findsNothing);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All accounts').last);
    await tester.pumpAndSettle();
    expect(find.text('Other account'), findsOneWidget);
    expect(find.text('Outside range'), findsNothing);

    await tester.tap(find.byTooltip('Clear date range'));
    await tester.pumpAndSettle();
    expect(find.text('All dates'), findsOneWidget);
    expect(find.text('Outside range'), findsOneWidget);
  });

  testWidgets('searches stored amounts exactly with either decimal separator', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final store = _TestStore()
      ..expenses.addAll([
        Expense(
          id: 1,
          amountInCents: 1234,
          category: 'Other',
          date: DateTime(2026, 12, 1),
          note: 'Office lunch',
        ),
        Expense(
          id: 2,
          amountInCents: 1235,
          category: 'Other',
          date: DateTime(2026, 12, 2),
          note: 'Coffee',
        ),
      ]);

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    for (final query in ['12.34', ' 12,34 ']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();
      expect(find.text('Office lunch'), findsOneWidget);
      expect(find.text('Coffee'), findsNothing);
      expect(find.text('24.69'), findsOneWidget);
    }

    await tester.enterText(search, '12.3');
    await tester.pumpAndSettle();
    expect(find.text('No expenses match these filters'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Office lunch'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('manages accounts and keeps excluded expenses in history', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final store = _TestStore()
      ..expenses.add(
        Expense(
          id: 1,
          amountInCents: 1200,
          category: 'food',
          date: DateTime.now(),
          note: 'Existing lunch',
        ),
      );

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Accounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), ' default account ');
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    expect(find.text('Use a different account name.'), findsOneWidget);
    expect(store.accounts, hasLength(1));
    await tester.enterText(find.byType(TextFormField), '  Travel  ');
    await tester.tap(find.text('Include in spending totals'));
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    expect(store.accounts.last.name, 'Travel');
    expect(store.accounts.last.includedInTotals, false);

    await tester.tap(find.text('Default account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Include in spending totals'));
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    expect(store.accounts.first.includedInTotals, false);
    expect(store.accounts.first.name, isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final expenseRow = find.ancestor(
      of: find.text('Existing lunch'),
      matching: find.byType(ListTile),
    );
    await tester.tap(expenseRow);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Travel').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(store.expenses.single.accountId, store.accounts.last.id);
    expect(find.text('0.00'), findsOneWidget);
    expect(find.text('Existing lunch'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Travel').last);
    await tester.pumpAndSettle();
    expect(find.text('Existing lunch'), findsOneWidget);

    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();
    expect(find.text('0.00'), findsOneWidget);
    expect(find.text('12.00'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Accounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Travel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Holiday');
    await tester.tap(find.text('Include in spending totals'));
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Existing lunch'), findsOneWidget);
    expect(find.text('Holiday'), findsWidgets);
    expect(find.text('12.00'), findsNWidgets(2));
  });

  testWidgets('keeps tracker actions compact on a phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MyApp(store: _TestStore()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    expect(find.byTooltip('This month'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('waits for the saved language before showing the app', (
    tester,
  ) async {
    final languageLoadGate = Completer<AppLanguage>();
    final store = _LanguageTestStore()..languageLoadGate = languageLoadGate;

    await tester.pumpWidget(MyApp(store: store));
    expect(find.byType(MaterialApp), findsNothing);

    languageLoadGate.complete(AppLanguage.romanian);
    await tester.pumpAndSettle();
    expect(find.text('Adaugă o cheltuială'), findsOneWidget);
  });

  testWidgets('changes and restores the language across the app', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final platform = tester.binding.platformDispatcher;
    platform.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(platform.clearLocalesTestValue);
    final store = _LanguageTestStore()
      ..accounts.add(const ExpenseAccount(2, 'Household wallet', true))
      ..categories.add(const ExpenseCategory('custom:tea', name: 'Tea budget'))
      ..expenses.add(
        Expense(
          id: 1,
          accountId: 2,
          amountInCents: 1234,
          category: 'custom:tea',
          date: DateTime.now(),
          note: 'Keep my note',
        ),
      );

    Future<void> choose(String settings, String tile, String option) async {
      await tester.tap(find.byTooltip(settings));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tile));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    await choose('Settings', 'App language', 'Română');
    expect(find.text('Limba aplicației'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Adaugă o cheltuială'), findsOneWidget);
    expect(find.text('12,34'), findsWidgets);
    expect(find.text('Tea budget'), findsOneWidget);
    expect(find.text('Keep my note'), findsOneWidget);
    expect(find.text('Household wallet'), findsOneWidget);
    await tester.ensureVisible(find.text('Keep my note'));
    await tester.tap(find.text('Keep my note'));
    await tester.pumpAndSettle();
    final amount = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(amount.controller.text, '12,34');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Adaugă o cheltuială'), findsOneWidget);

    await choose('Setări', 'Limba aplicației', 'English');
    expect(find.text('App language'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    platform.localesTestValue = const [Locale('ro', 'RO')];
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);

    await choose('Settings', 'App language', 'Device language');
    expect(find.text('Limba dispozitivului'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Adaugă o cheltuială'), findsOneWidget);
  });

  testWidgets('applies the display currency without changing amounts', (
    tester,
  ) async {
    final today = DateTime.now();
    final expense = Expense(
      id: 1,
      amountInCents: 1234,
      category: 'Other',
      date: today,
      note: 'Currency expense',
    );
    final store = _CurrencyTestStore()
      ..expenses.add(expense)
      ..income.add(
        IncomeEntry(id: 1, amountInCents: 5600, date: today, note: 'Pay'),
      )
      ..monthlyBudget = 5000
      ..rules.add(
        RecurringExpense(
          id: 1,
          expense: expense,
          frequency: ExpenseFrequency.monthly,
        ),
      );

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('12.34 EUR'), findsNothing);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('No currency'), findsOneWidget);
    await tester.tap(find.text('Display currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Euro (EUR)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.semanticsLabel, S.current.saving);
    store.currencySaveGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('EUR'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('12.34 EUR'), findsNWidgets(2));

    await tester.tap(find.text('Currency expense'));
    await tester.pumpAndSettle();
    final amount = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(amount.controller.text, '12.34');
    expect(find.text('EUR'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openMonthlyOverview(tester);
    expect(find.text('12.34 EUR'), findsWidgets);
    expect(find.text('50.00 EUR'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Income'));
    await tester.pumpAndSettle();
    expect(find.text('56.00 EUR'), findsNWidgets(2));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Recurring expenses'));
    await tester.pumpAndSettle();
    expect(find.text('12.34 EUR'), findsOneWidget);
    expect(store.expenses.single.amountInCents, 1234);
    expect(store.monthlyBudget, 5000);
  });

  testWidgets('opens Settings and returns to the tracker', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(MyApp(store: _TestStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('No app preferences available yet.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Expense history'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows large amounts on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = _TestStore()
      ..expenses.add(
        Expense(
          id: 1,
          amountInCents: 99999999999999,
          category: 'Food & drink',
          date: DateTime.now(),
          note: '',
        ),
      );

    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('999999999999.99'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Food & drink'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(ListTile, '999999999999.99'), findsOneWidget);
    await tester.tap(find.byTooltip('This month'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Food & drink'), 150);
    expect(find.text('Food & drink'), findsOneWidget);
    expect(find.text('999999999999.99'), findsNWidgets(2));

    final compare = find.text('Compare with previous month');
    await tester.scrollUntilVisible(compare, -150);
    await tester.tap(compare);
    await tester.pumpAndSettle();
    expect(find.text('Month-to-month comparison'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sets, edits, and clears category limits independently of the overall budget',
    (tester) async {
      final store = _historyStore()..monthlyBudget = 5000;
      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      await _openMonthlyOverview(tester);

      await _chooseBudgetCategory(tester, 'Shopping');
      final amount = find.widgetWithText(TextFormField, 'Monthly limit');
      await tester.enterText(amount, '25');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(store.categoryBudgets, {'Shopping': 2500});
      expect(find.text('25.00 remaining'), findsOneWidget);

      await _chooseBudgetCategory(tester, 'Transport');
      await tester.enterText(amount, '15');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(store.categoryBudgets['Transport'], 1500);
      expect(find.text('5.00 over budget'), findsOneWidget);

      await _chooseBudgetCategory(tester, 'Transport');
      expect(find.text('15.00'), findsOneWidget);
      await tester.enterText(amount, '30.50');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(find.text('10.50 remaining'), findsOneWidget);

      await _chooseBudgetCategory(tester, 'Transport');
      await tester.tap(find.text('Clear budget'));
      await tester.pumpAndSettle();
      expect(store.categoryBudgets, {'Shopping': 2500});
      expect(store.monthlyBudget, 5000);
      expect(find.text('Remaining budget'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('10.50 remaining'), findsNothing);
    },
  );

  testWidgets('shows a budget retry even when the expense read takes longer', (
    tester,
  ) async {
    final store = _TestStore()..monthlyBudget = 5000;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();
    final expenseLoadGate = Completer<void>();
    store
      ..expenseLoadGate = expenseLoadGate
      ..failNextBudgetLoad = true;
    await tester.tap(find.text('This month'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expenseLoadGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('No expenses this month'), findsOneWidget);
    await tester.tap(find.text('Could not load the monthly budget. Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Remaining budget'), findsOneWidget);
  });

  testWidgets(
    'shows only current month spending by category and budget status',
    (tester) async {
      final now = DateTime.now();
      final store = _TestStore()
        ..expenses.addAll([
          Expense(
            amountInCents: 1100,
            category: 'Bills',
            date: DateTime(now.year, now.month, 1),
            note: '',
          ),
          Expense(
            amountInCents: 800,
            category: 'Bills',
            date: DateTime(now.year, now.month + 1, 0),
            note: '',
          ),
          Expense(
            amountInCents: 1250,
            category: 'Transport',
            date: now,
            note: '',
          ),
          Expense(
            amountInCents: 4000,
            category: 'Shopping',
            date: DateTime(now.year, now.month, 0),
            note: '',
          ),
          Expense(
            amountInCents: 6000,
            category: 'Other',
            date: DateTime(now.year, now.month + 1, 1),
            note: '',
          ),
        ]);
      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      await _openMonthlyOverview(tester);

      expect(find.text('31.50'), findsOneWidget);
      expect(find.text('19.00'), findsOneWidget);
      expect(find.text('12.50'), findsOneWidget);
      expect(find.text('Shopping'), findsNothing);
      expect(find.text('Other'), findsNothing);
      expect(find.text('No monthly budget set'), findsOneWidget);

      await tester.tap(find.text('Set monthly budget'));
      await tester.pumpAndSettle();
      final amount = find.widgetWithText(TextFormField, 'Monthly limit');
      await tester.enterText(amount, '0');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(store.monthlyBudget, isNull);
      await tester.enterText(amount, '40,00');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(store.monthlyBudget, 4000);
      expect(find.text('Remaining budget'), findsOneWidget);
      expect(find.text('8.50'), findsOneWidget);

      await tester.tap(find.text('Edit monthly budget'));
      await tester.pumpAndSettle();
      await tester.enterText(amount, '30');
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(find.text('Over budget'), findsOneWidget);
      expect(find.text('1.50'), findsOneWidget);

      await tester.tap(find.text('Edit monthly budget'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear budget'));
      await tester.pumpAndSettle();
      expect(store.monthlyBudget, isNull);
      expect(find.text('No monthly budget set'), findsOneWidget);
      expect(find.text('31.50'), findsOneWidget);
    },
  );

  testWidgets('sorts and filters history while keeping the overall total', (
    tester,
  ) async {
    final store = _historyStore();
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Transport')).dy,
      lessThan(tester.getTopLeft(find.text('Bills')).dy),
    );
    expect(find.text('30.00'), findsOneWidget);

    await tester.tap(find.text('All categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bills').last);
    await tester.pumpAndSettle();
    expect(find.text('Transport'), findsNothing);
    expect(find.text('30.00'), findsOneWidget);

    await tester.tap(find.text('Bills').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All categories').last);
    await tester.pumpAndSettle();
    expect(find.text('Transport'), findsOneWidget);
  });

  testWidgets('edits and deletes the selected expense and updates the total', (
    tester,
  ) async {
    final store = _historyStore();
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Edit expense'), findsOneWidget);
    expect(find.text('20.00'), findsOneWidget);
    final amount = find.widgetWithText(TextFormField, 'Amount');
    await tester.enterText(amount, '25.50');
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.text('35.50'), findsOneWidget);
    expect(
      store.expenses.singleWhere((entry) => entry.id == 1).amountInCents,
      2550,
    );
    await _openMonthlyOverview(tester);
    expect(find.text('35.50'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _promptDelete(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.expenses, hasLength(2));

    store.failNextDelete = true;
    await _promptDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not delete the expense. Try again.'),
      findsOneWidget,
    );
    expect(find.text('35.50'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await _promptDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.expenses.single.id, 2);
    expect(find.text('Transport'), findsNothing);
    expect(find.text('10.00'), findsNWidgets(2));
    await _openMonthlyOverview(tester);
    expect(find.text('10.00'), findsNWidgets(2));
    expect(find.text('Transport'), findsNothing);
  });

  testWidgets('uses Flutter Intl and displays existing expenses', (
    tester,
  ) async {
    final store = _TestStore()
      ..expenses.add(
        Expense(
          amountInCents: 123456,
          category: 'Food & drink',
          date: DateTime(2026, 11, 18),
          note: 'Coffee',
        ),
      );
    tester.binding.platformDispatcher.localeTestValue = const Locale('fr');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold));
    expect(Localizations.localeOf(context), const Locale('en'));
    final strings = S.of(context);
    expect(find.text(strings.appTitle), findsOneWidget);
    expect(find.text(strings.categoryFoodAndDrink), findsOneWidget);
    expect(find.text('1234.56'), findsNWidgets(2));
    expect(find.textContaining('Coffee'), findsOneWidget);
  });

  testWidgets('can retry loading expenses', (tester) async {
    final store = _TestStore()..failNextLoad = true;
    await tester.pumpWidget(MyApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Could not load expenses. Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No expenses yet'), findsOneWidget);
  });

  testWidgets('validates required fields and defaults to today', (
    tester,
  ) async {
    final store = _TestStore();
    await _openForm(tester, store);

    final context = tester.element(find.byType(Form));
    expect(
      find.text(
        MaterialLocalizations.of(context).formatMediumDate(DateTime.now()),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '0');
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a positive amount'), findsOneWidget);
    expect(find.text('Choose a category.'), findsOneWidget);
    expect(store.expenses, isEmpty);
  });

  testWidgets('retries a failed save and shows the expense with no note', (
    tester,
  ) async {
    final store = _TestStore()..failNextSave = true;
    await _openForm(tester, store);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '12,35',
    );
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    final today = DateUtils.dateOnly(DateTime.now());
    final day = today.day == 1 ? 2 : 1;
    await tester.tap(find.text('$day').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save the expense. Try again.'), findsOneWidget);
    expect(store.expenses, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('12.35'), findsNWidgets(2));
    final expense = store.expenses.single;
    expect(expense.amountInCents, 1235);
    expect(expense.note, isEmpty);
    expect(expense.date, DateTime(today.year, today.month, day));
    await _openMonthlyOverview(tester);
    expect(find.text('12.35'), findsNWidgets(2));
  });
}

Future<void> _openMonthlyOverview(WidgetTester tester) async {
  await tester.tap(find.text('This month'));
  await tester.pumpAndSettle();
}

Future<void> _chooseBudgetCategory(WidgetTester tester, String category) async {
  final manageBudgets = find.text('Manage category budgets');
  await tester.ensureVisible(manageBudgets);
  await tester.tap(manageBudgets);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(SimpleDialog),
      matching: find.text(category),
    ),
  );
  await tester.pumpAndSettle();
}

_TestStore _historyStore() {
  final now = DateTime.now();
  return _TestStore()
    ..expenses.addAll([
      Expense(
        id: 2,
        amountInCents: 1000,
        category: 'Bills',
        date: DateTime(now.year, now.month, 2),
        note: '',
      ),
      Expense(
        id: 1,
        amountInCents: 2000,
        category: 'Transport',
        date: DateTime(now.year, now.month, 3),
        note: '',
      ),
    ]);
}

Future<void> _promptDelete(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Expense actions').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Delete expense'));
  await tester.pumpAndSettle();
}
