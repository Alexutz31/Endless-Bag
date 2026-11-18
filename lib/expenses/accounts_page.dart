import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_store.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  late Future<List<ExpenseAccount>> _accounts = widget.store.loadAccounts();

  void _reload() {
    final accounts = widget.store.loadAccounts();
    setState(() {
      _accounts = accounts;
    });
  }

  Future<void> _edit(
    List<ExpenseAccount> accounts, [
    ExpenseAccount? account,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AccountDialog(
        store: widget.store,
        accounts: accounts,
        account: account,
      ),
    );
    if (mounted && saved == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.accounts)),
      body: FutureBuilder<List<ExpenseAccount>>(
        future: _accounts,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: Text(strings.accountLoadError),
              ),
            );
          }
          final accounts = snapshot.requireData;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final account in accounts)
                    ListTile(
                      title: Text(account.name ?? strings.defaultAccount),
                      subtitle: Text(
                        account.includedInTotals
                            ? strings.accountIncluded
                            : strings.accountExcluded,
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _edit(accounts, account),
                    ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _edit(accounts),
                    icon: const Icon(Icons.add),
                    label: Text(strings.addAccount),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog({
    required this.store,
    required this.accounts,
    required this.account,
  });

  final ExpenseStore store;
  final List<ExpenseAccount> accounts;
  final ExpenseAccount? account;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  final _form = GlobalKey<FormState>();
  String? _name;
  late bool _included = widget.account?.includedInTotals ?? true;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _saving = true;
      _failed = false;
    });
    final account = widget.account;
    final keepDefaultName =
        account?.id == ExpenseAccount.defaultId &&
        account?.name == null &&
        _name == S.of(context).defaultAccount;
    try {
      await widget.store.saveAccount(
        keepDefaultName ? null : _name,
        _included,
        id: account?.id,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.account == null ? strings.addAccount : strings.editAccount,
        ),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: widget.account == null
                    ? ''
                    : widget.account?.name ?? strings.defaultAccount,
                enabled: !_saving,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: strings.accountName),
                validator: (value) {
                  final name = (value ?? '').trim().toLowerCase();
                  if (name.isEmpty) return strings.accountNameRequired;
                  final duplicate = widget.accounts.any(
                    (account) =>
                        account.id != widget.account?.id &&
                        (account.name ?? strings.defaultAccount)
                                .toLowerCase() ==
                            name,
                  );
                  return duplicate ? strings.accountNameDuplicate : null;
                },
                onSaved: (value) => _name = value!.trim(),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(strings.includeAccountInTotals),
                value: _included,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _included = value),
              ),
              if (_failed)
                Text(
                  strings.accountSaveError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? strings.saving : strings.saveAccount),
          ),
        ],
      ),
    );
  }
}
