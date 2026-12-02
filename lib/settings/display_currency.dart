enum DisplayCurrency {
  none(null),
  aud('AUD'),
  cad('CAD'),
  chf('CHF'),
  eur('EUR'),
  gbp('GBP'),
  ron('RON'),
  usd('USD');

  const DisplayCurrency(this.code);

  final String? code;

  static DisplayCurrency fromCode(String? code) => values.firstWhere(
    (currency) => currency.code == code,
    orElse: () => none,
  );
}

abstract interface class CurrencyPreferenceStore {
  Future<DisplayCurrency> loadDisplayCurrency();
  Future<void> saveDisplayCurrency(DisplayCurrency currency);
}
