import 'package:flutter/widgets.dart';

import 'app_language.dart';

class AppLanguagePreferences extends StatefulWidget {
  const AppLanguagePreferences({
    super.key,
    required this.store,
    required this.builder,
  });

  final AppLanguageStore? store;
  final Widget Function(AppLanguage) builder;

  @override
  State<AppLanguagePreferences> createState() => _AppLanguagePreferencesState();
}

class _AppLanguagePreferencesState extends State<AppLanguagePreferences> {
  late Future<AppLanguage>? _language = widget.store?.loadAppLanguage();

  @override
  void didUpdateWidget(AppLanguagePreferences oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      _language = widget.store?.loadAppLanguage();
    }
  }

  Future<void> _save(AppLanguage language) async {
    final store = widget.store;
    if (store == null) return;
    await store.saveAppLanguage(language);
    if (mounted && widget.store == store) {
      setState(() {
        _language = Future.value(language);
      });
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppLanguage>(
    key: ObjectKey(widget.store),
    future: _language,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting &&
          !snapshot.hasData) {
        return const SizedBox.shrink();
      }
      final language = snapshot.data ?? AppLanguage.device;
      return LanguageSelection(
        language: language,
        onChanged: widget.store == null ? null : _save,
        child: widget.builder(language),
      );
    },
  );
}

class LanguageSelection extends InheritedWidget {
  const LanguageSelection({
    super.key,
    required this.language,
    required this.onChanged,
    required super.child,
  });

  final AppLanguage language;
  final Future<void> Function(AppLanguage)? onChanged;

  static LanguageSelection? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageSelection>();

  @override
  bool updateShouldNotify(LanguageSelection oldWidget) =>
      language != oldWidget.language || onChanged != oldWidget.onChanged;
}
