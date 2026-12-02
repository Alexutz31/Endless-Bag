enum AppLanguage {
  device(null),
  english('en'),
  romanian('ro');

  const AppLanguage(this.code);

  final String? code;

  static AppLanguage fromCode(String? code) => values.firstWhere(
    (language) => language.code == code,
    orElse: () => device,
  );
}

abstract interface class AppLanguageStore {
  Future<AppLanguage> loadAppLanguage();
  Future<void> saveAppLanguage(AppLanguage language);
}
