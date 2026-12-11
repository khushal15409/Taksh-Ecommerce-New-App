/// The language the customer picked in the app (`en`, `hi`, `gu`, `mr`). The API client sends it as
/// `Accept-Language`, so server messages (availability, delivery charge, totals) come back in
/// the customer's language. Set from the app root whenever the locale changes.
class ApiLanguage {
  ApiLanguage._();

  static const supported = ['en', 'hi', 'gu', 'mr'];

  static String _code = 'en';

  static String get code => _code;

  static set code(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    _code = supported.contains(v) ? v : 'en';
  }
}
