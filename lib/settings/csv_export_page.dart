import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../expenses/expense_category_labels.dart';
import '../expenses/expense_csv.dart';
import '../expenses/expense_store.dart';
import '../generated/l10n.dart';
import 'ledger_document_files.dart';

class CsvExportPage extends StatefulWidget {
  const CsvExportPage({super.key, required this.store});

  final LedgerCsvStore store;

  @override
  State<CsvExportPage> createState() => _CsvExportPageState();
}

class _CsvExportPageState extends State<CsvExportPage> {
  DateTimeRange? _dateRange;
  bool _saving = false;

  Future<void> _selectDates() async {
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
    );
    if (mounted && range != null) setState(() => _dateRange = range);
  }

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = S.of(context);
    final range = _dateRange;
    setState(() => _saving = true);
    try {
      final ledger = await widget.store.loadCsvTransactions(
        from: range?.start,
        through: range?.end,
      );
      if (!mounted) return;
      if (ledger.transactions.isEmpty) {
        _show(strings.noCsvTransactions);
        return;
      }
      final input = (
        transactions: ledger.transactions,
        labels: expenseCategoryLabels(strings, ledger.categories),
        defaultAccount: strings.defaultAccount,
      );
      final bytes = await compute(
        (input) => encodeLedgerCsv(
          input.transactions,
          categoryLabels: input.labels,
          defaultAccount: input.defaultAccount,
        ),
        input,
      );
      if (!mounted) return;
      if (bytes.length > maxLedgerDocumentBytes) {
        _show(strings.csvExportTooLarge);
        return;
      }
      final saved = await LedgerDocumentFiles.saveCsv(bytes);
      if (mounted && saved) _show(strings.csvSaved);
    } catch (_) {
      if (mounted) _show(strings.csvSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final range = _dateRange;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.csvExport)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(strings.csvExportPrivacy),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.date_range_outlined),
                    title: Text(strings.filterByDateRange),
                    subtitle: Text(
                      range == null
                          ? strings.allDates
                          : strings.historyDateRange(
                              localizations.formatShortDate(range.start),
                              localizations.formatShortDate(range.end),
                            ),
                    ),
                    onTap: _saving ? null : _selectDates,
                    trailing: range == null
                        ? null
                        : IconButton(
                            tooltip: strings.clearDateRange,
                            onPressed: _saving
                                ? null
                                : () => setState(() => _dateRange = null),
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(strings.saveCsvFile),
                  ),
                  if (_saving) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(semanticsLabel: strings.saving),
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
