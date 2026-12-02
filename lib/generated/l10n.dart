// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Endless Bag`
  String get appTitle {
    return Intl.message('Endless Bag', name: 'appTitle', desc: '', args: []);
  }

  /// `App language`
  String get appLanguage {
    return Intl.message(
      'App language',
      name: 'appLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Device language`
  String get deviceLanguage {
    return Intl.message(
      'Device language',
      name: 'deviceLanguage',
      desc: '',
      args: [],
    );
  }

  /// `English`
  String get languageEnglish {
    return Intl.message('English', name: 'languageEnglish', desc: '', args: []);
  }

  /// `Română`
  String get languageRomanian {
    return Intl.message('Română', name: 'languageRomanian', desc: '', args: []);
  }

  /// `Could not change the app language. Try again.`
  String get languageSaveError {
    return Intl.message(
      'Could not change the app language. Try again.',
      name: 'languageSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `No app preferences available yet.`
  String get noAppPreferences {
    return Intl.message(
      'No app preferences available yet.',
      name: 'noAppPreferences',
      desc: '',
      args: [],
    );
  }

  /// `Backup and restore`
  String get backupAndRestore {
    return Intl.message(
      'Backup and restore',
      name: 'backupAndRestore',
      desc: '',
      args: [],
    );
  }

  /// `Backup files contain readable financial data. Choose a private folder or account.`
  String get backupPrivacy {
    return Intl.message(
      'Backup files contain readable financial data. Choose a private folder or account.',
      name: 'backupPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Save backup file`
  String get saveBackupFile {
    return Intl.message(
      'Save backup file',
      name: 'saveBackupFile',
      desc: '',
      args: [],
    );
  }

  /// `Restore from backup file`
  String get restoreBackupFile {
    return Intl.message(
      'Restore from backup file',
      name: 'restoreBackupFile',
      desc: '',
      args: [],
    );
  }

  /// `No manual backup saved yet.`
  String get noBackupExport {
    return Intl.message(
      'No manual backup saved yet.',
      name: 'noBackupExport',
      desc: '',
      args: [],
    );
  }

  /// `Last manual backup saved {date} at {time}`
  String lastBackupExport(String date, String time) {
    return Intl.message(
      'Last manual backup saved $date at $time',
      name: 'lastBackupExport',
      desc: '',
      args: [date, time],
    );
  }

  /// `Backup operation in progress`
  String get backupInProgress {
    return Intl.message(
      'Backup operation in progress',
      name: 'backupInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Manage automatic backup and its status in your device settings.`
  String get systemBackupStatus {
    return Intl.message(
      'Manage automatic backup and its status in your device settings.',
      name: 'systemBackupStatus',
      desc: '',
      args: [],
    );
  }

  /// `Could not load the last backup date. Retry`
  String get backupDateError {
    return Intl.message(
      'Could not load the last backup date. Retry',
      name: 'backupDateError',
      desc: '',
      args: [],
    );
  }

  /// `Backup file saved.`
  String get backupSaved {
    return Intl.message(
      'Backup file saved.',
      name: 'backupSaved',
      desc: '',
      args: [],
    );
  }

  /// `Backup file saved. The app could not record the export date.`
  String get backupSavedWithoutDate {
    return Intl.message(
      'Backup file saved. The app could not record the export date.',
      name: 'backupSavedWithoutDate',
      desc: '',
      args: [],
    );
  }

  /// `This ledger exceeds the 25 MiB backup file limit.`
  String get backupTooLarge {
    return Intl.message(
      'This ledger exceeds the 25 MiB backup file limit.',
      name: 'backupTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the backup. Check available storage and try again.`
  String get backupSaveError {
    return Intl.message(
      'Could not save the backup. Check available storage and try again.',
      name: 'backupSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the file. Check access to its location and try again.`
  String get backupOpenError {
    return Intl.message(
      'Could not open the file. Check access to its location and try again.',
      name: 'backupOpenError',
      desc: '',
      args: [],
    );
  }

  /// `Choose a valid Endless Bag backup file no larger than 25 MiB.`
  String get backupInvalid {
    return Intl.message(
      'Choose a valid Endless Bag backup file no larger than 25 MiB.',
      name: 'backupInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Replace the local ledger?`
  String get restoreBackupTitle {
    return Intl.message(
      'Replace the local ledger?',
      name: 'restoreBackupTitle',
      desc: '',
      args: [],
    );
  }

  /// `Restoring replaces all local expenses, income, accounts, categories, budgets, and recurring schedules with the records in this file. Cancel if you want to save a copy of your current ledger first.`
  String get restoreBackupWarning {
    return Intl.message(
      'Restoring replaces all local expenses, income, accounts, categories, budgets, and recurring schedules with the records in this file. Cancel if you want to save a copy of your current ledger first.',
      name: 'restoreBackupWarning',
      desc: '',
      args: [],
    );
  }

  /// `Replace local ledger`
  String get restoreBackupConfirm {
    return Intl.message(
      'Replace local ledger',
      name: 'restoreBackupConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Could not restore the backup. Your current ledger is still available. Try again.`
  String get backupRestoreError {
    return Intl.message(
      'Could not restore the backup. Your current ledger is still available. Try again.',
      name: 'backupRestoreError',
      desc: '',
      args: [],
    );
  }

  /// `Ledger restored.`
  String get backupRestored {
    return Intl.message(
      'Ledger restored.',
      name: 'backupRestored',
      desc: '',
      args: [],
    );
  }

  /// `Export to CSV`
  String get csvExport {
    return Intl.message('Export to CSV', name: 'csvExport', desc: '', args: []);
  }

  /// `Save expenses and income to a file you can open in a spreadsheet. Choose a private location for the file.`
  String get csvExportPrivacy {
    return Intl.message(
      'Save expenses and income to a file you can open in a spreadsheet. Choose a private location for the file.',
      name: 'csvExportPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Save CSV file`
  String get saveCsvFile {
    return Intl.message(
      'Save CSV file',
      name: 'saveCsvFile',
      desc: '',
      args: [],
    );
  }

  /// `No expenses or income to export for these dates.`
  String get noCsvTransactions {
    return Intl.message(
      'No expenses or income to export for these dates.',
      name: 'noCsvTransactions',
      desc: '',
      args: [],
    );
  }

  /// `This export exceeds 25 MiB. Choose a shorter date range.`
  String get csvExportTooLarge {
    return Intl.message(
      'This export exceeds 25 MiB. Choose a shorter date range.',
      name: 'csvExportTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `CSV file saved.`
  String get csvSaved {
    return Intl.message(
      'CSV file saved.',
      name: 'csvSaved',
      desc: '',
      args: [],
    );
  }

  /// `Could not export the CSV file. Check available storage and try again.`
  String get csvSaveError {
    return Intl.message(
      'Could not export the CSV file. Check available storage and try again.',
      name: 'csvSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Display currency`
  String get displayCurrency {
    return Intl.message(
      'Display currency',
      name: 'displayCurrency',
      desc: '',
      args: [],
    );
  }

  /// `The currency code appears beside amounts. Stored values stay the same.`
  String get displayCurrencyExplanation {
    return Intl.message(
      'The currency code appears beside amounts. Stored values stay the same.',
      name: 'displayCurrencyExplanation',
      desc: '',
      args: [],
    );
  }

  /// `No currency`
  String get noDisplayCurrency {
    return Intl.message(
      'No currency',
      name: 'noDisplayCurrency',
      desc: '',
      args: [],
    );
  }

  /// `Australian dollar`
  String get currencyAustralianDollar {
    return Intl.message(
      'Australian dollar',
      name: 'currencyAustralianDollar',
      desc: '',
      args: [],
    );
  }

  /// `Canadian dollar`
  String get currencyCanadianDollar {
    return Intl.message(
      'Canadian dollar',
      name: 'currencyCanadianDollar',
      desc: '',
      args: [],
    );
  }

  /// `Swiss franc`
  String get currencySwissFranc {
    return Intl.message(
      'Swiss franc',
      name: 'currencySwissFranc',
      desc: '',
      args: [],
    );
  }

  /// `Euro`
  String get currencyEuro {
    return Intl.message('Euro', name: 'currencyEuro', desc: '', args: []);
  }

  /// `British pound`
  String get currencyBritishPound {
    return Intl.message(
      'British pound',
      name: 'currencyBritishPound',
      desc: '',
      args: [],
    );
  }

  /// `Romanian leu`
  String get currencyRomanianLeu {
    return Intl.message(
      'Romanian leu',
      name: 'currencyRomanianLeu',
      desc: '',
      args: [],
    );
  }

  /// `US dollar`
  String get currencyUsDollar {
    return Intl.message(
      'US dollar',
      name: 'currencyUsDollar',
      desc: '',
      args: [],
    );
  }

  /// `{name} ({code})`
  String currencyOption(String name, String code) {
    return Intl.message(
      '$name ($code)',
      name: 'currencyOption',
      desc: '',
      args: [name, code],
    );
  }

  /// `Could not change the display currency. Try again.`
  String get currencySaveError {
    return Intl.message(
      'Could not change the display currency. Try again.',
      name: 'currencySaveError',
      desc: '',
      args: [],
    );
  }

  /// `Add expense`
  String get addExpense {
    return Intl.message('Add expense', name: 'addExpense', desc: '', args: []);
  }

  /// `Could not load expenses. Retry`
  String get expenseLoadError {
    return Intl.message(
      'Could not load expenses. Retry',
      name: 'expenseLoadError',
      desc: '',
      args: [],
    );
  }

  /// `No expenses yet`
  String get noExpenses {
    return Intl.message(
      'No expenses yet',
      name: 'noExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get amount {
    return Intl.message('Amount', name: 'amount', desc: '', args: []);
  }

  /// `Enter a positive amount with up to two decimal places.`
  String get invalidAmount {
    return Intl.message(
      'Enter a positive amount with up to two decimal places.',
      name: 'invalidAmount',
      desc: '',
      args: [],
    );
  }

  /// `Category`
  String get category {
    return Intl.message('Category', name: 'category', desc: '', args: []);
  }

  /// `Filter by category`
  String get filterByCategory {
    return Intl.message(
      'Filter by category',
      name: 'filterByCategory',
      desc: '',
      args: [],
    );
  }

  /// `All categories`
  String get allCategories {
    return Intl.message(
      'All categories',
      name: 'allCategories',
      desc: '',
      args: [],
    );
  }

  /// `No expenses match these filters`
  String get noMatchingExpenses {
    return Intl.message(
      'No expenses match these filters',
      name: 'noMatchingExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Total spending`
  String get totalSpending {
    return Intl.message(
      'Total spending',
      name: 'totalSpending',
      desc: '',
      args: [],
    );
  }

  /// `Expense history`
  String get expenseHistory {
    return Intl.message(
      'Expense history',
      name: 'expenseHistory',
      desc: '',
      args: [],
    );
  }

  /// `Search by note or amount`
  String get searchExpenseHistory {
    return Intl.message(
      'Search by note or amount',
      name: 'searchExpenseHistory',
      desc: '',
      args: [],
    );
  }

  /// `Clear search`
  String get clearExpenseSearch {
    return Intl.message(
      'Clear search',
      name: 'clearExpenseSearch',
      desc: '',
      args: [],
    );
  }

  /// `This month`
  String get thisMonth {
    return Intl.message('This month', name: 'thisMonth', desc: '', args: []);
  }

  /// `Compare with previous month`
  String get comparePreviousMonth {
    return Intl.message(
      'Compare with previous month',
      name: 'comparePreviousMonth',
      desc: '',
      args: [],
    );
  }

  /// `Month-to-month comparison`
  String get monthlyComparison {
    return Intl.message(
      'Month-to-month comparison',
      name: 'monthlyComparison',
      desc: '',
      args: [],
    );
  }

  /// `Expenses`
  String get comparisonExpenses {
    return Intl.message(
      'Expenses',
      name: 'comparisonExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Income minus expenses`
  String get comparisonNet {
    return Intl.message(
      'Income minus expenses',
      name: 'comparisonNet',
      desc: '',
      args: [],
    );
  }

  /// `Spending change`
  String get comparisonSpendingChange {
    return Intl.message(
      'Spending change',
      name: 'comparisonSpendingChange',
      desc: '',
      args: [],
    );
  }

  /// `Spending change by category`
  String get comparisonByCategory {
    return Intl.message(
      'Spending change by category',
      name: 'comparisonByCategory',
      desc: '',
      args: [],
    );
  }

  /// `Selected month {selected} · Previous month {previous}`
  String comparisonCategoryAmounts(String selected, String previous) {
    return Intl.message(
      'Selected month $selected · Previous month $previous',
      name: 'comparisonCategoryAmounts',
      desc: '',
      args: [selected, previous],
    );
  }

  /// `No category spending in either month`
  String get noComparisonExpenses {
    return Intl.message(
      'No category spending in either month',
      name: 'noComparisonExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Monthly overview`
  String get monthlyOverview {
    return Intl.message(
      'Monthly overview',
      name: 'monthlyOverview',
      desc: '',
      args: [],
    );
  }

  /// `Monthly spending`
  String get monthlySpending {
    return Intl.message(
      'Monthly spending',
      name: 'monthlySpending',
      desc: '',
      args: [],
    );
  }

  /// `Spending by category`
  String get spendingByCategory {
    return Intl.message(
      'Spending by category',
      name: 'spendingByCategory',
      desc: '',
      args: [],
    );
  }

  /// `No expenses this month`
  String get noMonthlyExpenses {
    return Intl.message(
      'No expenses this month',
      name: 'noMonthlyExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Monthly budget`
  String get monthlyBudget {
    return Intl.message(
      'Monthly budget',
      name: 'monthlyBudget',
      desc: '',
      args: [],
    );
  }

  /// `No monthly budget set`
  String get noMonthlyBudget {
    return Intl.message(
      'No monthly budget set',
      name: 'noMonthlyBudget',
      desc: '',
      args: [],
    );
  }

  /// `Remaining budget`
  String get remainingBudget {
    return Intl.message(
      'Remaining budget',
      name: 'remainingBudget',
      desc: '',
      args: [],
    );
  }

  /// `Over budget`
  String get overBudget {
    return Intl.message('Over budget', name: 'overBudget', desc: '', args: []);
  }

  /// `Set monthly budget`
  String get setMonthlyBudget {
    return Intl.message(
      'Set monthly budget',
      name: 'setMonthlyBudget',
      desc: '',
      args: [],
    );
  }

  /// `Edit monthly budget`
  String get editMonthlyBudget {
    return Intl.message(
      'Edit monthly budget',
      name: 'editMonthlyBudget',
      desc: '',
      args: [],
    );
  }

  /// `Monthly limit`
  String get monthlyLimit {
    return Intl.message(
      'Monthly limit',
      name: 'monthlyLimit',
      desc: '',
      args: [],
    );
  }

  /// `Save budget`
  String get saveBudget {
    return Intl.message('Save budget', name: 'saveBudget', desc: '', args: []);
  }

  /// `Clear budget`
  String get clearBudget {
    return Intl.message(
      'Clear budget',
      name: 'clearBudget',
      desc: '',
      args: [],
    );
  }

  /// `Could not load the monthly budget. Retry`
  String get budgetLoadError {
    return Intl.message(
      'Could not load the monthly budget. Retry',
      name: 'budgetLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the monthly budget. Try again.`
  String get budgetSaveError {
    return Intl.message(
      'Could not update the monthly budget. Try again.',
      name: 'budgetSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Manage category budgets`
  String get manageCategoryBudgets {
    return Intl.message(
      'Manage category budgets',
      name: 'manageCategoryBudgets',
      desc: '',
      args: [],
    );
  }

  /// `Choose a category`
  String get chooseBudgetCategory {
    return Intl.message(
      'Choose a category',
      name: 'chooseBudgetCategory',
      desc: '',
      args: [],
    );
  }

  /// `Budget for {category}`
  String categoryBudgetTitle(String category) {
    return Intl.message(
      'Budget for $category',
      name: 'categoryBudgetTitle',
      desc: '',
      args: [category],
    );
  }

  /// `Limit {amount}`
  String categoryBudgetLimit(String amount) {
    return Intl.message(
      'Limit $amount',
      name: 'categoryBudgetLimit',
      desc: '',
      args: [amount],
    );
  }

  /// `{amount} remaining`
  String categoryBudgetRemaining(String amount) {
    return Intl.message(
      '$amount remaining',
      name: 'categoryBudgetRemaining',
      desc: '',
      args: [amount],
    );
  }

  /// `{amount} over budget`
  String categoryBudgetExceeded(String amount) {
    return Intl.message(
      '$amount over budget',
      name: 'categoryBudgetExceeded',
      desc: '',
      args: [amount],
    );
  }

  /// `Could not load category budgets. Retry`
  String get categoryBudgetLoadError {
    return Intl.message(
      'Could not load category budgets. Retry',
      name: 'categoryBudgetLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the category budget. Try again.`
  String get categoryBudgetSaveError {
    return Intl.message(
      'Could not update the category budget. Try again.',
      name: 'categoryBudgetSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Expense actions`
  String get expenseActions {
    return Intl.message(
      'Expense actions',
      name: 'expenseActions',
      desc: '',
      args: [],
    );
  }

  /// `Edit expense`
  String get editExpense {
    return Intl.message(
      'Edit expense',
      name: 'editExpense',
      desc: '',
      args: [],
    );
  }

  /// `Delete expense`
  String get deleteExpense {
    return Intl.message(
      'Delete expense',
      name: 'deleteExpense',
      desc: '',
      args: [],
    );
  }

  /// `Delete expense?`
  String get deleteExpenseTitle {
    return Intl.message(
      'Delete expense?',
      name: 'deleteExpenseTitle',
      desc: '',
      args: [],
    );
  }

  /// `This expense will be permanently removed.`
  String get deleteExpenseMessage {
    return Intl.message(
      'This expense will be permanently removed.',
      name: 'deleteExpenseMessage',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get confirmDelete {
    return Intl.message('Delete', name: 'confirmDelete', desc: '', args: []);
  }

  /// `Could not delete the expense. Try again.`
  String get expenseDeleteError {
    return Intl.message(
      'Could not delete the expense. Try again.',
      name: 'expenseDeleteError',
      desc: '',
      args: [],
    );
  }

  /// `Choose a category.`
  String get categoryRequired {
    return Intl.message(
      'Choose a category.',
      name: 'categoryRequired',
      desc: '',
      args: [],
    );
  }

  /// `Date`
  String get expenseDate {
    return Intl.message('Date', name: 'expenseDate', desc: '', args: []);
  }

  /// `Note (optional)`
  String get optionalNote {
    return Intl.message(
      'Note (optional)',
      name: 'optionalNote',
      desc: '',
      args: [],
    );
  }

  /// `Save expense`
  String get saveExpense {
    return Intl.message(
      'Save expense',
      name: 'saveExpense',
      desc: '',
      args: [],
    );
  }

  /// `Saving…`
  String get saving {
    return Intl.message('Saving…', name: 'saving', desc: '', args: []);
  }

  /// `Could not save the expense. Try again.`
  String get expenseSaveError {
    return Intl.message(
      'Could not save the expense. Try again.',
      name: 'expenseSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Food & drink`
  String get categoryFoodAndDrink {
    return Intl.message(
      'Food & drink',
      name: 'categoryFoodAndDrink',
      desc: '',
      args: [],
    );
  }

  /// `Transport`
  String get categoryTransport {
    return Intl.message(
      'Transport',
      name: 'categoryTransport',
      desc: '',
      args: [],
    );
  }

  /// `Shopping`
  String get categoryShopping {
    return Intl.message(
      'Shopping',
      name: 'categoryShopping',
      desc: '',
      args: [],
    );
  }

  /// `Bills`
  String get categoryBills {
    return Intl.message('Bills', name: 'categoryBills', desc: '', args: []);
  }

  /// `Entertainment`
  String get categoryEntertainment {
    return Intl.message(
      'Entertainment',
      name: 'categoryEntertainment',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get categoryOther {
    return Intl.message('Other', name: 'categoryOther', desc: '', args: []);
  }

  /// `Accounts`
  String get accounts {
    return Intl.message('Accounts', name: 'accounts', desc: '', args: []);
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Default account`
  String get defaultAccount {
    return Intl.message(
      'Default account',
      name: 'defaultAccount',
      desc: '',
      args: [],
    );
  }

  /// `All accounts`
  String get allAccounts {
    return Intl.message(
      'All accounts',
      name: 'allAccounts',
      desc: '',
      args: [],
    );
  }

  /// `Filter by account`
  String get filterByAccount {
    return Intl.message(
      'Filter by account',
      name: 'filterByAccount',
      desc: '',
      args: [],
    );
  }

  /// `Add account`
  String get addAccount {
    return Intl.message('Add account', name: 'addAccount', desc: '', args: []);
  }

  /// `Edit account`
  String get editAccount {
    return Intl.message(
      'Edit account',
      name: 'editAccount',
      desc: '',
      args: [],
    );
  }

  /// `Account name`
  String get accountName {
    return Intl.message(
      'Account name',
      name: 'accountName',
      desc: '',
      args: [],
    );
  }

  /// `Use a different account name.`
  String get accountNameDuplicate {
    return Intl.message(
      'Use a different account name.',
      name: 'accountNameDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `Enter an account name`
  String get accountNameRequired {
    return Intl.message(
      'Enter an account name',
      name: 'accountNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Include in spending totals`
  String get includeAccountInTotals {
    return Intl.message(
      'Include in spending totals',
      name: 'includeAccountInTotals',
      desc: '',
      args: [],
    );
  }

  /// `Included in spending totals`
  String get accountIncluded {
    return Intl.message(
      'Included in spending totals',
      name: 'accountIncluded',
      desc: '',
      args: [],
    );
  }

  /// `Excluded from spending totals`
  String get accountExcluded {
    return Intl.message(
      'Excluded from spending totals',
      name: 'accountExcluded',
      desc: '',
      args: [],
    );
  }

  /// `Could not load accounts. Tap to retry.`
  String get accountLoadError {
    return Intl.message(
      'Could not load accounts. Tap to retry.',
      name: 'accountLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not save account. Try again.`
  String get accountSaveError {
    return Intl.message(
      'Could not save account. Try again.',
      name: 'accountSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Save account`
  String get saveAccount {
    return Intl.message(
      'Save account',
      name: 'saveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Filter by date range`
  String get filterByDateRange {
    return Intl.message(
      'Filter by date range',
      name: 'filterByDateRange',
      desc: '',
      args: [],
    );
  }

  /// `All dates`
  String get allDates {
    return Intl.message('All dates', name: 'allDates', desc: '', args: []);
  }

  /// `Clear date range`
  String get clearDateRange {
    return Intl.message(
      'Clear date range',
      name: 'clearDateRange',
      desc: '',
      args: [],
    );
  }

  /// `{start} – {end}`
  String historyDateRange(String start, String end) {
    return Intl.message(
      '$start – $end',
      name: 'historyDateRange',
      desc: '',
      args: [start, end],
    );
  }

  /// `Manage categories`
  String get manageCategories {
    return Intl.message(
      'Manage categories',
      name: 'manageCategories',
      desc: '',
      args: [],
    );
  }

  /// `Add category`
  String get addCategory {
    return Intl.message(
      'Add category',
      name: 'addCategory',
      desc: '',
      args: [],
    );
  }

  /// `Add subcategory to {parent}`
  String addSubcategoryTo(String parent) {
    return Intl.message(
      'Add subcategory to $parent',
      name: 'addSubcategoryTo',
      desc: '',
      args: [parent],
    );
  }

  /// `Rename category`
  String get editCategory {
    return Intl.message(
      'Rename category',
      name: 'editCategory',
      desc: '',
      args: [],
    );
  }

  /// `Rename subcategory`
  String get editSubcategory {
    return Intl.message(
      'Rename subcategory',
      name: 'editSubcategory',
      desc: '',
      args: [],
    );
  }

  /// `Category name`
  String get categoryName {
    return Intl.message(
      'Category name',
      name: 'categoryName',
      desc: '',
      args: [],
    );
  }

  /// `Enter a category name`
  String get categoryNameRequired {
    return Intl.message(
      'Enter a category name',
      name: 'categoryNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Choose a name without the › symbol.`
  String get categoryNameInvalidSeparator {
    return Intl.message(
      'Choose a name without the › symbol.',
      name: 'categoryNameInvalidSeparator',
      desc: '',
      args: [],
    );
  }

  /// `Use a different name in this group.`
  String get categoryNameDuplicate {
    return Intl.message(
      'Use a different name in this group.',
      name: 'categoryNameDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `Could not load categories. Tap to retry.`
  String get categoryLoadError {
    return Intl.message(
      'Could not load categories. Tap to retry.',
      name: 'categoryLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the category. Try again.`
  String get categorySaveError {
    return Intl.message(
      'Could not save the category. Try again.',
      name: 'categorySaveError',
      desc: '',
      args: [],
    );
  }

  /// `Save category`
  String get saveCategory {
    return Intl.message(
      'Save category',
      name: 'saveCategory',
      desc: '',
      args: [],
    );
  }

  /// `{parent} › {child}`
  String subcategoryPath(String parent, String child) {
    return Intl.message(
      '$parent › $child',
      name: 'subcategoryPath',
      desc: '',
      args: [parent, child],
    );
  }

  /// `Previous month`
  String get previousMonth {
    return Intl.message(
      'Previous month',
      name: 'previousMonth',
      desc: '',
      args: [],
    );
  }

  /// `Next month`
  String get nextMonth {
    return Intl.message('Next month', name: 'nextMonth', desc: '', args: []);
  }

  /// `Direct spending`
  String get directCategorySpending {
    return Intl.message(
      'Direct spending',
      name: 'directCategorySpending',
      desc: '',
      args: [],
    );
  }

  /// `Income`
  String get income {
    return Intl.message('Income', name: 'income', desc: '', args: []);
  }

  /// `Total income`
  String get totalIncome {
    return Intl.message(
      'Total income',
      name: 'totalIncome',
      desc: '',
      args: [],
    );
  }

  /// `Add income`
  String get addIncome {
    return Intl.message('Add income', name: 'addIncome', desc: '', args: []);
  }

  /// `Edit income`
  String get editIncome {
    return Intl.message('Edit income', name: 'editIncome', desc: '', args: []);
  }

  /// `Delete income`
  String get deleteIncome {
    return Intl.message(
      'Delete income',
      name: 'deleteIncome',
      desc: '',
      args: [],
    );
  }

  /// `Delete this income entry permanently?`
  String get deleteIncomeMessage {
    return Intl.message(
      'Delete this income entry permanently?',
      name: 'deleteIncomeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Save income`
  String get saveIncome {
    return Intl.message('Save income', name: 'saveIncome', desc: '', args: []);
  }

  /// `No income recorded yet`
  String get noIncome {
    return Intl.message(
      'No income recorded yet',
      name: 'noIncome',
      desc: '',
      args: [],
    );
  }

  /// `Could not load income. Tap to retry.`
  String get incomeLoadError {
    return Intl.message(
      'Could not load income. Tap to retry.',
      name: 'incomeLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not save income. Try again.`
  String get incomeSaveError {
    return Intl.message(
      'Could not save income. Try again.',
      name: 'incomeSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete income. Try again.`
  String get incomeDeleteError {
    return Intl.message(
      'Could not delete income. Try again.',
      name: 'incomeDeleteError',
      desc: '',
      args: [],
    );
  }

  /// `Recurring expenses`
  String get recurringExpenses {
    return Intl.message(
      'Recurring expenses',
      name: 'recurringExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Add recurring expense`
  String get addRecurringExpense {
    return Intl.message(
      'Add recurring expense',
      name: 'addRecurringExpense',
      desc: '',
      args: [],
    );
  }

  /// `Edit recurring expense`
  String get editRecurringExpense {
    return Intl.message(
      'Edit recurring expense',
      name: 'editRecurringExpense',
      desc: '',
      args: [],
    );
  }

  /// `Repeats`
  String get recurringFrequency {
    return Intl.message(
      'Repeats',
      name: 'recurringFrequency',
      desc: '',
      args: [],
    );
  }

  /// `Weekly`
  String get recurringWeekly {
    return Intl.message('Weekly', name: 'recurringWeekly', desc: '', args: []);
  }

  /// `Monthly`
  String get recurringMonthly {
    return Intl.message(
      'Monthly',
      name: 'recurringMonthly',
      desc: '',
      args: [],
    );
  }

  /// `Yearly`
  String get recurringYearly {
    return Intl.message('Yearly', name: 'recurringYearly', desc: '', args: []);
  }

  /// `First occurrence`
  String get recurringStartDate {
    return Intl.message(
      'First occurrence',
      name: 'recurringStartDate',
      desc: '',
      args: [],
    );
  }

  /// `Changes apply to future occurrences.`
  String get recurringEditsApplyNext {
    return Intl.message(
      'Changes apply to future occurrences.',
      name: 'recurringEditsApplyNext',
      desc: '',
      args: [],
    );
  }

  /// `Next on {date}`
  String recurringNextOn(String date) {
    return Intl.message(
      'Next on $date',
      name: 'recurringNextOn',
      desc: '',
      args: [date],
    );
  }

  /// `Save schedule`
  String get saveRecurringExpense {
    return Intl.message(
      'Save schedule',
      name: 'saveRecurringExpense',
      desc: '',
      args: [],
    );
  }

  /// `No recurring expenses yet`
  String get noRecurringExpenses {
    return Intl.message(
      'No recurring expenses yet',
      name: 'noRecurringExpenses',
      desc: '',
      args: [],
    );
  }

  /// `Could not load recurring expenses. Tap to retry.`
  String get recurringLoadError {
    return Intl.message(
      'Could not load recurring expenses. Tap to retry.',
      name: 'recurringLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the schedule. Try again.`
  String get recurringSaveError {
    return Intl.message(
      'Could not save the schedule. Try again.',
      name: 'recurringSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Choose today or a future date.`
  String get recurringStartInPast {
    return Intl.message(
      'Choose today or a future date.',
      name: 'recurringStartInPast',
      desc: '',
      args: [],
    );
  }

  /// `Stop recurring expense`
  String get stopRecurringExpense {
    return Intl.message(
      'Stop recurring expense',
      name: 'stopRecurringExpense',
      desc: '',
      args: [],
    );
  }

  /// `Stop future occurrences? Expenses already recorded will remain in history.`
  String get stopRecurringMessage {
    return Intl.message(
      'Stop future occurrences? Expenses already recorded will remain in history.',
      name: 'stopRecurringMessage',
      desc: '',
      args: [],
    );
  }

  /// `Stop schedule`
  String get confirmStopRecurring {
    return Intl.message(
      'Stop schedule',
      name: 'confirmStopRecurring',
      desc: '',
      args: [],
    );
  }

  /// `Could not stop the schedule. Try again.`
  String get recurringStopError {
    return Intl.message(
      'Could not stop the schedule. Try again.',
      name: 'recurringStopError',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ro'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
