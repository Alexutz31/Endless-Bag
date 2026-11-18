import 'package:endless_bag/expenses/expense_store.dart';
import 'package:endless_bag/generated/l10n.dart';
import 'package:endless_bag/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestStore implements ExpenseStore {
  final expenses = <Expense>[];
  bool failNextLoad = false;
  bool failNextSave = false;
  bool failNextDelete = false;

  @override
  Future<List<Expense>> load() async {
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

Future<void> _openForm(WidgetTester tester, _TestStore store) async {
  await tester.pumpWidget(MyApp(store: store));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add expense'));
  await tester.pumpAndSettle();
}

void main() {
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
    tester.binding.platformDispatcher.localeTestValue = const Locale('ro');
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
  });
}

_TestStore _historyStore() => _TestStore()
  ..expenses.addAll([
    Expense(
      id: 2,
      amountInCents: 1000,
      category: 'Bills',
      date: DateTime(2026, 11, 2),
      note: '',
    ),
    Expense(
      id: 1,
      amountInCents: 2000,
      category: 'Transport',
      date: DateTime(2026, 11, 3),
      note: '',
    ),
  ]);

Future<void> _promptDelete(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Expense actions').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Delete expense'));
  await tester.pumpAndSettle();
}
