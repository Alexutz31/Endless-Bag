import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import 'app_language.dart';

String appLanguageLabel(S strings, AppLanguage language) => switch (language) {
  AppLanguage.device => strings.deviceLanguage,
  AppLanguage.english => strings.languageEnglish,
  AppLanguage.romanian => strings.languageRomanian,
};

Future<AppLanguage?> showAppLanguagePicker(
  BuildContext context,
  AppLanguage selected,
) => showDialog<AppLanguage>(
  context: context,
  builder: (context) {
    final strings = S.of(context);
    return SimpleDialog(
      title: Text(strings.appLanguage),
      children: [
        for (final language in AppLanguage.values)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, language),
            child: Semantics(
              selected: language == selected,
              child: Row(
                children: [
                  Expanded(child: Text(appLanguageLabel(strings, language))),
                  if (language == selected) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  },
);
