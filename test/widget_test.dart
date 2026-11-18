import 'package:endless_bag/expenses/expense_store.dart';
import 'package:endless_bag/generated/l10n.dart';
import 'package:endless_bag/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestStore implements ExpenseStore {
  final expenses = <Expense>[];
  bool failNextLoad = false;
  bool failNextSave = false;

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
}

Future<void> _openForm(WidgetTester tester, _TestStore store) async {
  await tester.pumpWidget(MyApp(store: store));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add expense'));
  await tester.pumpAndSettle();
}

void main() {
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
    expect(find.text('1234.56'), findsOneWidget);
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
    expect(find.text('12.35'), findsOneWidget);
    final expense = store.expenses.single;
    expect(expense.amountInCents, 1235);
    expect(expense.note, isEmpty);
    expect(expense.date, DateTime(today.year, today.month, day));
  });
}
