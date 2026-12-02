import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../expenses/expense_backup.dart';
import '../expenses/expense_store.dart';
import '../generated/l10n.dart';
import 'app_language_picker.dart';
import 'app_language_preferences.dart';
import 'csv_export_page.dart';
import 'currency_picker.dart';
import 'currency_preferences.dart';
import 'ledger_document_files.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.onManageCategories,
    this.backups,
    this.csvStore,
  });

  final VoidCallback onManageCategories;

  final LedgerBackupStore? backups;
  final LedgerCsvStore? csvStore;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

enum _SettingsOperation { preference, backup }

class _SettingsPageState extends State<SettingsPage> {
  late Future<DateTime?>? _lastExport = widget.backups?.lastBackupExport();
  _SettingsOperation? _operation;

  bool get _busy => _operation != null;

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _chooseLanguage(LanguageSelection selection) async {
    final save = selection.onChanged;
    if (_busy || save == null) return;

    final selected = await showAppLanguagePicker(context, selection.language);
    if (!mounted ||
        selected == null ||
        selected == LanguageSelection.maybeOf(context)?.language) {
      return;
    }
    final strings = S.of(context);
    setState(() => _operation = _SettingsOperation.preference);
    try {
      await save(selected);
    } catch (_) {
      if (mounted) _show(strings.languageSaveError);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _chooseCurrency(CurrencyDisplay display) async {
    final save = display.onChanged;
    if (_busy || save == null) return;

    final selected = await showCurrencyPicker(context, display.currency);
    if (!mounted ||
        selected == null ||
        selected == CurrencyDisplay.maybeOf(context)?.currency) {
      return;
    }
    final strings = S.of(context);
    setState(() => _operation = _SettingsOperation.preference);
    try {
      await save(selected);
    } catch (_) {
      if (mounted) _show(strings.currencySaveError);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _save(LedgerBackupStore store) async {
    if (_busy) return;

    final strings = S.of(context);
    setState(() => _operation = _SettingsOperation.backup);
    try {
      final backup = await store.createBackup();
      final bytes = await compute((backup) => backup.encode(), backup);
      if (!mounted) return;
      final saved = await LedgerDocumentFiles.saveBackup(bytes);
      if (!saved || !mounted) return;

      final now = DateTime.now();
      try {
        await store.recordBackupExport(now);
      } catch (_) {
        if (mounted) _show(strings.backupSavedWithoutDate);
        return;
      }
      if (!mounted) return;
      setState(() => _lastExport = Future.value(now));
      _show(strings.backupSaved);
    } on FormatException {
      if (mounted) _show(strings.backupTooLarge);
    } catch (_) {
      if (mounted) _show(strings.backupSaveError);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _restore(LedgerBackupStore store) async {
    if (_busy) return;

    final strings = S.of(context);
    setState(() => _operation = _SettingsOperation.backup);
    try {
      final bytes = await LedgerDocumentFiles.openBackup();
      if (bytes == null || !mounted) return;

      final LedgerBackup backup;
      try {
        backup = await compute(LedgerBackup.decode, bytes);
        await store.validateBackup(backup);
      } catch (_) {
        if (mounted) _show(strings.backupInvalid);
        return;
      }
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.restoreBackupTitle),
          content: Text(strings.restoreBackupWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.restoreBackupConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await store.restoreBackup(backup);
      } catch (_) {
        if (mounted) _show(strings.backupRestoreError);
        return;
      }
      if (mounted) Navigator.pop(context, true);
    } on PlatformException catch (error) {
      if (!mounted) return;
      _show(
        error.code == 'invalid_backup'
            ? strings.backupInvalid
            : strings.backupOpenError,
      );
    } catch (_) {
      if (mounted) _show(strings.backupOpenError);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final backups = widget.backups;
    final csvStore = widget.csvStore;
    final currency = CurrencyDisplay.maybeOf(context);
    final language = LanguageSelection.maybeOf(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.settings)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.category_outlined),
                    title: Text(strings.manageCategories),
                    onTap: _busy ? null : widget.onManageCategories,
                  ),
                  const Divider(),
                  if (language != null && language.onChanged != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.language),
                      title: Text(strings.appLanguage),
                      subtitle: Text(
                        appLanguageLabel(strings, language.language),
                      ),
                      onTap: _busy ? null : () => _chooseLanguage(language),
                    ),
                    if (currency?.onChanged != null ||
                        csvStore != null ||
                        backups != null)
                      const Divider(),
                  ],
                  if (currency != null && currency.onChanged != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.currency_exchange),
                      title: Text(strings.displayCurrency),
                      subtitle: Text(
                        currency.currency.code ?? strings.noDisplayCurrency,
                      ),
                      onTap: _busy ? null : () => _chooseCurrency(currency),
                    ),
                    if (csvStore != null || backups != null) const Divider(),
                  ],
                  if (csvStore != null) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.table_chart_outlined),
                      title: Text(strings.csvExport),
                      onTap: _busy
                          ? null
                          : () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => CsvExportPage(store: csvStore),
                              ),
                            ),
                    ),
                    if (backups != null) const Divider(),
                  ],
                  if (backups == null &&
                      csvStore == null &&
                      currency?.onChanged == null &&
                      language?.onChanged == null)
                    Text(strings.noAppPreferences),
                  if (backups != null) ...[
                    Text(
                      strings.backupAndRestore,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(strings.backupPrivacy),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.save_outlined),
                      title: Text(strings.saveBackupFile),
                      onTap: _busy ? null : () => _save(backups),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.restore),
                      title: Text(strings.restoreBackupFile),
                      onTap: _busy ? null : () => _restore(backups),
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<DateTime?>(
                      future: _lastExport,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _lastExport = backups.lastBackupExport();
                                  }),
                            child: Text(strings.backupDateError),
                          );
                        }
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const SizedBox.shrink();
                        }
                        final date = snapshot.data?.toLocal();
                        if (date == null) return Text(strings.noBackupExport);
                        final day = localizations.formatMediumDate(date);
                        final time = localizations.formatTimeOfDay(
                          TimeOfDay.fromDateTime(date),
                          alwaysUse24HourFormat:
                              MediaQuery.alwaysUse24HourFormatOf(context),
                        );
                        return Text(strings.lastBackupExport(day, time));
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(strings.systemBackupStatus),
                  ],
                  if (_busy) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      semanticsLabel:
                          _operation == _SettingsOperation.preference
                          ? strings.saving
                          : strings.backupInProgress,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
