// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ro locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ro';

  static String m0(parent) => "Adaugă o subcategorie la ${parent}";

  static String m1(amount) => "Depășire: ${amount}";

  static String m2(amount) => "Limită: ${amount}";

  static String m3(amount) => "Sumă rămasă: ${amount}";

  static String m4(category) => "Buget pentru ${category}";

  static String m5(selected, previous) =>
      "Luna selectată ${selected} · Luna precedentă ${previous}";

  static String m6(name, code) => "${name} (${code})";

  static String m7(start, end) => "${start} – ${end}";

  static String m8(date, time) =>
      "Ultima copie manuală a fost salvată pe ${date}, la ${time}";

  static String m9(date) => "Următoarea înregistrare: ${date}";

  static String m10(parent, child) => "${parent} › ${child}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "account": MessageLookupByLibrary.simpleMessage("Cont"),
    "accountExcluded": MessageLookupByLibrary.simpleMessage(
      "Exclus din totalul cheltuielilor",
    ),
    "accountIncluded": MessageLookupByLibrary.simpleMessage(
      "Inclus în totalul cheltuielilor",
    ),
    "accountLoadError": MessageLookupByLibrary.simpleMessage(
      "Conturile nu au putut fi încărcate. Atinge pentru a încerca din nou.",
    ),
    "accountName": MessageLookupByLibrary.simpleMessage("Numele contului"),
    "accountNameDuplicate": MessageLookupByLibrary.simpleMessage(
      "Alege alt nume pentru cont.",
    ),
    "accountNameRequired": MessageLookupByLibrary.simpleMessage(
      "Introdu numele contului",
    ),
    "accountSaveError": MessageLookupByLibrary.simpleMessage(
      "Contul nu a putut fi salvat. Încearcă din nou.",
    ),
    "accounts": MessageLookupByLibrary.simpleMessage("Conturi"),
    "addAccount": MessageLookupByLibrary.simpleMessage("Adaugă un cont"),
    "addCategory": MessageLookupByLibrary.simpleMessage("Adaugă o categorie"),
    "addExpense": MessageLookupByLibrary.simpleMessage("Adaugă o cheltuială"),
    "addIncome": MessageLookupByLibrary.simpleMessage("Adaugă un venit"),
    "addRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Adaugă o cheltuială recurentă",
    ),
    "addSubcategoryTo": m0,
    "allAccounts": MessageLookupByLibrary.simpleMessage("Toate conturile"),
    "allCategories": MessageLookupByLibrary.simpleMessage("Toate categoriile"),
    "allDates": MessageLookupByLibrary.simpleMessage("Toate datele"),
    "amount": MessageLookupByLibrary.simpleMessage("Sumă"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Limba aplicației"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Endless Bag"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Copii de siguranță și restaurare",
    ),
    "backupDateError": MessageLookupByLibrary.simpleMessage(
      "Data ultimei copii nu a putut fi încărcată. Încearcă din nou",
    ),
    "backupInProgress": MessageLookupByLibrary.simpleMessage(
      "Operațiune de backup în curs",
    ),
    "backupInvalid": MessageLookupByLibrary.simpleMessage(
      "Alege o copie de siguranță Endless Bag validă, de cel mult 25 MiB.",
    ),
    "backupOpenError": MessageLookupByLibrary.simpleMessage(
      "Fișierul nu a putut fi deschis. Verifică accesul la locația lui și încearcă din nou.",
    ),
    "backupPrivacy": MessageLookupByLibrary.simpleMessage(
      "Fișierele de rezervă conțin date financiare în format lizibil. Alege un dosar sau un cont privat.",
    ),
    "backupRestoreError": MessageLookupByLibrary.simpleMessage(
      "Copia de siguranță nu a putut fi restaurată. Registrul actual rămâne disponibil. Încearcă din nou.",
    ),
    "backupRestored": MessageLookupByLibrary.simpleMessage(
      "Registrul a fost restaurat.",
    ),
    "backupSaveError": MessageLookupByLibrary.simpleMessage(
      "Copia de siguranță nu a putut fi salvată. Verifică spațiul disponibil și încearcă din nou.",
    ),
    "backupSaved": MessageLookupByLibrary.simpleMessage(
      "Copia de siguranță a fost salvată.",
    ),
    "backupSavedWithoutDate": MessageLookupByLibrary.simpleMessage(
      "Copia de siguranță a fost salvată. Aplicația nu a putut înregistra data exportului.",
    ),
    "backupTooLarge": MessageLookupByLibrary.simpleMessage(
      "Registrul depășește limita de 25 MiB pentru fișierul de rezervă.",
    ),
    "budgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Bugetul lunar nu a putut fi încărcat. Încearcă din nou",
    ),
    "budgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Bugetul lunar nu a putut fi actualizat. Încearcă din nou.",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Categorie"),
    "categoryBills": MessageLookupByLibrary.simpleMessage("Facturi"),
    "categoryBudgetExceeded": m1,
    "categoryBudgetLimit": m2,
    "categoryBudgetLoadError": MessageLookupByLibrary.simpleMessage(
      "Bugetele pe categorii nu au putut fi încărcate. Încearcă din nou",
    ),
    "categoryBudgetRemaining": m3,
    "categoryBudgetSaveError": MessageLookupByLibrary.simpleMessage(
      "Bugetul categoriei nu a putut fi actualizat. Încearcă din nou.",
    ),
    "categoryBudgetTitle": m4,
    "categoryEntertainment": MessageLookupByLibrary.simpleMessage(
      "Divertisment",
    ),
    "categoryFoodAndDrink": MessageLookupByLibrary.simpleMessage(
      "Mâncare și băuturi",
    ),
    "categoryLoadError": MessageLookupByLibrary.simpleMessage(
      "Categoriile nu au putut fi încărcate. Atinge pentru a încerca din nou.",
    ),
    "categoryName": MessageLookupByLibrary.simpleMessage("Numele categoriei"),
    "categoryNameDuplicate": MessageLookupByLibrary.simpleMessage(
      "Alege alt nume în acest grup.",
    ),
    "categoryNameInvalidSeparator": MessageLookupByLibrary.simpleMessage(
      "Alege un nume fără simbolul ›.",
    ),
    "categoryNameRequired": MessageLookupByLibrary.simpleMessage(
      "Introdu numele categoriei",
    ),
    "categoryOther": MessageLookupByLibrary.simpleMessage("Altele"),
    "categoryRequired": MessageLookupByLibrary.simpleMessage(
      "Alege o categorie.",
    ),
    "categorySaveError": MessageLookupByLibrary.simpleMessage(
      "Categoria nu a putut fi salvată. Încearcă din nou.",
    ),
    "categoryShopping": MessageLookupByLibrary.simpleMessage("Cumpărături"),
    "categoryTransport": MessageLookupByLibrary.simpleMessage("Transport"),
    "chooseBudgetCategory": MessageLookupByLibrary.simpleMessage(
      "Alege o categorie",
    ),
    "clearBudget": MessageLookupByLibrary.simpleMessage("Elimină bugetul"),
    "clearDateRange": MessageLookupByLibrary.simpleMessage(
      "Elimină intervalul de date",
    ),
    "clearExpenseSearch": MessageLookupByLibrary.simpleMessage(
      "Șterge căutarea",
    ),
    "comparePreviousMonth": MessageLookupByLibrary.simpleMessage(
      "Compară cu luna precedentă",
    ),
    "comparisonByCategory": MessageLookupByLibrary.simpleMessage(
      "Variația cheltuielilor pe categorii",
    ),
    "comparisonCategoryAmounts": m5,
    "comparisonExpenses": MessageLookupByLibrary.simpleMessage("Cheltuieli"),
    "comparisonNet": MessageLookupByLibrary.simpleMessage(
      "Venituri minus cheltuieli",
    ),
    "comparisonSpendingChange": MessageLookupByLibrary.simpleMessage(
      "Variația cheltuielilor",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Șterge"),
    "confirmStopRecurring": MessageLookupByLibrary.simpleMessage(
      "Oprește programarea",
    ),
    "csvExport": MessageLookupByLibrary.simpleMessage("Exportă în format CSV"),
    "csvExportPrivacy": MessageLookupByLibrary.simpleMessage(
      "Salvează cheltuielile și veniturile într-un fișier pe care îl poți deschide într-o foaie de calcul. Alege o locație privată.",
    ),
    "csvExportTooLarge": MessageLookupByLibrary.simpleMessage(
      "Fișierul de export depășește 25 MiB. Alege un interval mai scurt.",
    ),
    "csvSaveError": MessageLookupByLibrary.simpleMessage(
      "Fișierul CSV nu a putut fi exportat. Verifică spațiul disponibil și încearcă din nou.",
    ),
    "csvSaved": MessageLookupByLibrary.simpleMessage(
      "Fișierul CSV a fost salvat.",
    ),
    "currencyAustralianDollar": MessageLookupByLibrary.simpleMessage(
      "Dolar australian",
    ),
    "currencyBritishPound": MessageLookupByLibrary.simpleMessage(
      "Liră sterlină",
    ),
    "currencyCanadianDollar": MessageLookupByLibrary.simpleMessage(
      "Dolar canadian",
    ),
    "currencyEuro": MessageLookupByLibrary.simpleMessage("Euro"),
    "currencyOption": m6,
    "currencyRomanianLeu": MessageLookupByLibrary.simpleMessage("Leu românesc"),
    "currencySaveError": MessageLookupByLibrary.simpleMessage(
      "Moneda afișată nu a putut fi schimbată. Încearcă din nou.",
    ),
    "currencySwissFranc": MessageLookupByLibrary.simpleMessage(
      "Franc elvețian",
    ),
    "currencyUsDollar": MessageLookupByLibrary.simpleMessage("Dolar american"),
    "defaultAccount": MessageLookupByLibrary.simpleMessage("Cont implicit"),
    "deleteExpense": MessageLookupByLibrary.simpleMessage("Șterge cheltuiala"),
    "deleteExpenseMessage": MessageLookupByLibrary.simpleMessage(
      "Cheltuiala va fi ștearsă definitiv.",
    ),
    "deleteExpenseTitle": MessageLookupByLibrary.simpleMessage(
      "Ștergi cheltuiala?",
    ),
    "deleteIncome": MessageLookupByLibrary.simpleMessage("Șterge venitul"),
    "deleteIncomeMessage": MessageLookupByLibrary.simpleMessage(
      "Ștergi definitiv acest venit?",
    ),
    "deviceLanguage": MessageLookupByLibrary.simpleMessage(
      "Limba dispozitivului",
    ),
    "directCategorySpending": MessageLookupByLibrary.simpleMessage(
      "Cheltuieli directe",
    ),
    "displayCurrency": MessageLookupByLibrary.simpleMessage("Monedă afișată"),
    "displayCurrencyExplanation": MessageLookupByLibrary.simpleMessage(
      "Codul monedei apare lângă sume. Valorile salvate rămân aceleași.",
    ),
    "editAccount": MessageLookupByLibrary.simpleMessage("Modifică contul"),
    "editCategory": MessageLookupByLibrary.simpleMessage(
      "Redenumește categoria",
    ),
    "editExpense": MessageLookupByLibrary.simpleMessage("Modifică cheltuiala"),
    "editIncome": MessageLookupByLibrary.simpleMessage("Modifică venitul"),
    "editMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Modifică bugetul lunar",
    ),
    "editRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Modifică cheltuiala recurentă",
    ),
    "editSubcategory": MessageLookupByLibrary.simpleMessage(
      "Redenumește subcategoria",
    ),
    "expenseActions": MessageLookupByLibrary.simpleMessage(
      "Acțiuni pentru cheltuială",
    ),
    "expenseDate": MessageLookupByLibrary.simpleMessage("Dată"),
    "expenseDeleteError": MessageLookupByLibrary.simpleMessage(
      "Cheltuiala nu a putut fi ștearsă. Încearcă din nou.",
    ),
    "expenseHistory": MessageLookupByLibrary.simpleMessage(
      "Istoricul cheltuielilor",
    ),
    "expenseLoadError": MessageLookupByLibrary.simpleMessage(
      "Cheltuielile nu au putut fi încărcate. Încearcă din nou",
    ),
    "expenseSaveError": MessageLookupByLibrary.simpleMessage(
      "Cheltuiala nu a putut fi salvată. Încearcă din nou.",
    ),
    "filterByAccount": MessageLookupByLibrary.simpleMessage(
      "Filtrează după cont",
    ),
    "filterByCategory": MessageLookupByLibrary.simpleMessage(
      "Filtrează după categorie",
    ),
    "filterByDateRange": MessageLookupByLibrary.simpleMessage(
      "Filtrează după intervalul de date",
    ),
    "historyDateRange": m7,
    "includeAccountInTotals": MessageLookupByLibrary.simpleMessage(
      "Include în totalul cheltuielilor",
    ),
    "income": MessageLookupByLibrary.simpleMessage("Venituri"),
    "incomeDeleteError": MessageLookupByLibrary.simpleMessage(
      "Venitul nu a putut fi șters. Încearcă din nou.",
    ),
    "incomeLoadError": MessageLookupByLibrary.simpleMessage(
      "Veniturile nu au putut fi încărcate. Atinge pentru a încerca din nou.",
    ),
    "incomeSaveError": MessageLookupByLibrary.simpleMessage(
      "Venitul nu a putut fi salvat. Încearcă din nou.",
    ),
    "invalidAmount": MessageLookupByLibrary.simpleMessage(
      "Introdu o sumă pozitivă, cu cel mult două zecimale.",
    ),
    "languageEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "languageRomanian": MessageLookupByLibrary.simpleMessage("Română"),
    "languageSaveError": MessageLookupByLibrary.simpleMessage(
      "Limba aplicației nu a putut fi schimbată. Încearcă din nou.",
    ),
    "lastBackupExport": m8,
    "manageCategories": MessageLookupByLibrary.simpleMessage(
      "Gestionează categoriile",
    ),
    "manageCategoryBudgets": MessageLookupByLibrary.simpleMessage(
      "Gestionează bugetele pe categorii",
    ),
    "monthlyBudget": MessageLookupByLibrary.simpleMessage("Buget lunar"),
    "monthlyComparison": MessageLookupByLibrary.simpleMessage(
      "Comparație lunară",
    ),
    "monthlyLimit": MessageLookupByLibrary.simpleMessage("Limită lunară"),
    "monthlyOverview": MessageLookupByLibrary.simpleMessage("Situația lunară"),
    "monthlySpending": MessageLookupByLibrary.simpleMessage(
      "Cheltuieli lunare",
    ),
    "nextMonth": MessageLookupByLibrary.simpleMessage("Luna următoare"),
    "noAppPreferences": MessageLookupByLibrary.simpleMessage(
      "Nu există încă preferințe pentru aplicație.",
    ),
    "noBackupExport": MessageLookupByLibrary.simpleMessage(
      "Nu ai salvat încă nicio copie de siguranță manuală.",
    ),
    "noComparisonExpenses": MessageLookupByLibrary.simpleMessage(
      "Nu există cheltuieli pe categorii în niciuna dintre luni",
    ),
    "noCsvTransactions": MessageLookupByLibrary.simpleMessage(
      "Nu există cheltuieli sau venituri de exportat pentru aceste date.",
    ),
    "noDisplayCurrency": MessageLookupByLibrary.simpleMessage("Fără monedă"),
    "noExpenses": MessageLookupByLibrary.simpleMessage(
      "Nu ai înregistrat încă nicio cheltuială",
    ),
    "noIncome": MessageLookupByLibrary.simpleMessage(
      "Nu ai înregistrat încă niciun venit",
    ),
    "noMatchingExpenses": MessageLookupByLibrary.simpleMessage(
      "Nicio cheltuială nu corespunde acestor filtre",
    ),
    "noMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Nu ai stabilit un buget lunar",
    ),
    "noMonthlyExpenses": MessageLookupByLibrary.simpleMessage(
      "Nu există cheltuieli în această lună",
    ),
    "noRecurringExpenses": MessageLookupByLibrary.simpleMessage(
      "Nu ai încă nicio cheltuială recurentă",
    ),
    "optionalNote": MessageLookupByLibrary.simpleMessage("Notă (opțional)"),
    "overBudget": MessageLookupByLibrary.simpleMessage("Buget depășit"),
    "previousMonth": MessageLookupByLibrary.simpleMessage("Luna precedentă"),
    "recurringEditsApplyNext": MessageLookupByLibrary.simpleMessage(
      "Modificările se aplică înregistrărilor viitoare.",
    ),
    "recurringExpenses": MessageLookupByLibrary.simpleMessage(
      "Cheltuieli recurente",
    ),
    "recurringFrequency": MessageLookupByLibrary.simpleMessage("Frecvență"),
    "recurringLoadError": MessageLookupByLibrary.simpleMessage(
      "Cheltuielile recurente nu au putut fi încărcate. Atinge pentru a încerca din nou.",
    ),
    "recurringMonthly": MessageLookupByLibrary.simpleMessage("Lunar"),
    "recurringNextOn": m9,
    "recurringSaveError": MessageLookupByLibrary.simpleMessage(
      "Programarea nu a putut fi salvată. Încearcă din nou.",
    ),
    "recurringStartDate": MessageLookupByLibrary.simpleMessage(
      "Prima înregistrare",
    ),
    "recurringStartInPast": MessageLookupByLibrary.simpleMessage(
      "Alege ziua de azi sau o dată viitoare.",
    ),
    "recurringStopError": MessageLookupByLibrary.simpleMessage(
      "Programarea nu a putut fi oprită. Încearcă din nou.",
    ),
    "recurringWeekly": MessageLookupByLibrary.simpleMessage("Săptămânal"),
    "recurringYearly": MessageLookupByLibrary.simpleMessage("Anual"),
    "remainingBudget": MessageLookupByLibrary.simpleMessage("Buget rămas"),
    "restoreBackupConfirm": MessageLookupByLibrary.simpleMessage(
      "Înlocuiește registrul local",
    ),
    "restoreBackupFile": MessageLookupByLibrary.simpleMessage(
      "Restaurează dintr-o copie de siguranță",
    ),
    "restoreBackupTitle": MessageLookupByLibrary.simpleMessage(
      "Înlocuiești registrul local?",
    ),
    "restoreBackupWarning": MessageLookupByLibrary.simpleMessage(
      "Restaurarea înlocuiește toate cheltuielile, veniturile, conturile, categoriile, bugetele și programările recurente locale cu datele din fișier. Anulează dacă vrei să salvezi mai întâi o copie a registrului actual.",
    ),
    "saveAccount": MessageLookupByLibrary.simpleMessage("Salvează contul"),
    "saveBackupFile": MessageLookupByLibrary.simpleMessage(
      "Salvează o copie de siguranță",
    ),
    "saveBudget": MessageLookupByLibrary.simpleMessage("Salvează bugetul"),
    "saveCategory": MessageLookupByLibrary.simpleMessage("Salvează categoria"),
    "saveCsvFile": MessageLookupByLibrary.simpleMessage(
      "Salvează fișierul CSV",
    ),
    "saveExpense": MessageLookupByLibrary.simpleMessage("Salvează cheltuiala"),
    "saveIncome": MessageLookupByLibrary.simpleMessage("Salvează venitul"),
    "saveRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Salvează programarea",
    ),
    "saving": MessageLookupByLibrary.simpleMessage("Se salvează…"),
    "searchExpenseHistory": MessageLookupByLibrary.simpleMessage(
      "Caută după notă sau sumă",
    ),
    "setMonthlyBudget": MessageLookupByLibrary.simpleMessage(
      "Stabilește bugetul lunar",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Setări"),
    "spendingByCategory": MessageLookupByLibrary.simpleMessage(
      "Cheltuieli pe categorii",
    ),
    "stopRecurringExpense": MessageLookupByLibrary.simpleMessage(
      "Oprește cheltuiala recurentă",
    ),
    "stopRecurringMessage": MessageLookupByLibrary.simpleMessage(
      "Oprești înregistrările viitoare? Cheltuielile deja înregistrate vor rămâne în istoric.",
    ),
    "subcategoryPath": m10,
    "systemBackupStatus": MessageLookupByLibrary.simpleMessage(
      "Gestionează copiile de siguranță automate și verifică starea lor în setările dispozitivului.",
    ),
    "thisMonth": MessageLookupByLibrary.simpleMessage("Luna aceasta"),
    "totalIncome": MessageLookupByLibrary.simpleMessage("Total venituri"),
    "totalSpending": MessageLookupByLibrary.simpleMessage("Total cheltuieli"),
  };
}
