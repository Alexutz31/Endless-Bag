# Flutter localization

Flutter Intl loads the app's user-facing text from ARB files in `lib/l10n/`.
English and Romanian are supported. The app follows the device language by
default and uses English when none of the preferred languages is supported.
[App languages](app-languages.md)

## Update app text

1. Add or update the message in the English and Romanian ARB files.
2. Run `dart run intl_utils:generate` from the repository root.
3. Reference the generated accessor through `S.of(context)` and commit the ARB
   and generated changes together.

Translate the default category labels in the ARB files. Category IDs are stored with
expenses in SQLite and stay the same across languages. Custom category names
and user-entered notes display as entered.
