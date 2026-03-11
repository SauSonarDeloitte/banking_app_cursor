/// App-wide currency and number formatting helpers.
class CurrencyHelper {
  CurrencyHelper._();

  static const String defaultCurrencyCode = 'EUR';

  /// Formats amount for display (e.g. "1,234.56 EUR").
  static String formatAmount(double amount, [String currencyCode = defaultCurrencyCode]) {
    final sign = amount < 0 ? '−' : '';
    final abs = amount.abs();
    final intPart = abs.floor().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    final decPart = (abs - abs.floor()).toStringAsFixed(2).split('.').last;
    return '$sign$intPart.$decPart $currencyCode';
  }

  /// Parses user input to double; returns null if invalid.
  static double? parseAmount(String input) {
    var trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Support either "1234.56" or "1234,56" user input.
    if (trimmed.contains(',') && !trimmed.contains('.')) {
      trimmed = trimmed.replaceAll(',', '.');
    }
    final cleaned = trimmed.replaceAll(RegExp(r'[\s]'), '');
    return double.tryParse(cleaned);
  }
}
