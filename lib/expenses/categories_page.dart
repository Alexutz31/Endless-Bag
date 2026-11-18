import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'expense_category_labels.dart';
import 'expense_store.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late Future<List<ExpenseCategory>> _categories = widget.store
      .loadCategories();

  void _reload() {
    final categories = widget.store.loadCategories();
    setState(() {
      _categories = categories;
    });
  }

  Future<void> _edit({
    required List<ExpenseCategory> categories,
    required Map<String, String> names,
    ExpenseCategory? category,
    ExpenseCategory? parent,
  }) async {
    final strings = S.of(context);
    final parentId = category?.parentId ?? parent?.id;
    final siblingNames = {
      for (final sibling in categories)
        if (sibling.parentId == parentId && sibling.id != category?.id)
          names[sibling.id]!.toLowerCase(),
    };
    final String title;
    if (category != null) {
      title = parentId == null ? strings.editCategory : strings.editSubcategory;
    } else {
      title = parent == null
          ? strings.addCategory
          : strings.addSubcategoryTo(names[parent.id]!);
    }
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CategoryDialog(
        title: title,
        initialName: names[category?.id] ?? '',
        siblingNames: siblingNames,
        save: (name) => category == null
            ? widget.store.addCategory(name, parentId: parentId)
            : widget.store.renameCategory(category.id, name),
      ),
    );
    if (mounted && saved == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.manageCategories)),
      body: FutureBuilder<List<ExpenseCategory>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: Text(strings.categoryLoadError),
              ),
            );
          }
          final categories = snapshot.requireData;
          final names = expenseCategoryNames(strings, categories);
          final groups = expenseCategoryGroups(categories);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  FilledButton.icon(
                    onPressed: () =>
                        _edit(categories: categories, names: names),
                    icon: const Icon(Icons.add),
                    label: Text(strings.addCategory),
                  ),
                  const SizedBox(height: 12),
                  for (final category
                      in groups[null] ?? const <ExpenseCategory>[]) ...[
                    ListTile(
                      title: Text(names[category.id]!),
                      leading: const Icon(Icons.edit_outlined),
                      onTap: () => _edit(
                        categories: categories,
                        names: names,
                        category: category,
                      ),
                      trailing: IconButton(
                        tooltip: strings.addSubcategoryTo(names[category.id]!),
                        icon: const Icon(Icons.add),
                        onPressed: () => _edit(
                          categories: categories,
                          names: names,
                          parent: category,
                        ),
                      ),
                    ),
                    for (final child
                        in groups[category.id] ?? const <ExpenseCategory>[])
                      ListTile(
                        contentPadding: const EdgeInsetsDirectional.only(
                          start: 40,
                          end: 16,
                        ),
                        title: Text(names[child.id]!),
                        leading: const Icon(Icons.edit_outlined),
                        onTap: () => _edit(
                          categories: categories,
                          names: names,
                          category: child,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({
    required this.title,
    required this.initialName,
    required this.siblingNames,
    required this.save,
  });

  final String title;
  final String initialName;
  final Set<String> siblingNames;
  final Future<void> Function(String name) save;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _form = GlobalKey<FormState>();
  late String _name;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      if (_name != widget.initialName) await widget.save(_name);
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
        title: Text(widget.title),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: widget.initialName,
                enabled: !_saving,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: strings.categoryName),
                validator: (value) {
                  final name = (value ?? '').trim();
                  if (name.isEmpty) return strings.categoryNameRequired;
                  if (name.contains('›')) {
                    return strings.categoryNameInvalidSeparator;
                  }
                  return widget.siblingNames.contains(name.toLowerCase())
                      ? strings.categoryNameDuplicate
                      : null;
                },
                onSaved: (value) => _name = value!.trim(),
              ),
              if (_failed)
                Text(
                  strings.categorySaveError,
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
            child: Text(_saving ? strings.saving : strings.saveCategory),
          ),
        ],
      ),
    );
  }
}
