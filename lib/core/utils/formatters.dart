import 'package:intl/intl.dart';

abstract final class Fmt {
  static final _usd = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  static final _usdPrecise =
      NumberFormat.currency(symbol: r'$', decimalDigits: 4);
  static final _compact = NumberFormat.compactCurrency(symbol: r'$');

  /// Prices under $1 get extra precision so small-cap coins stay readable.
  static String price(double value) =>
      value < 1 ? _usdPrecise.format(value) : _usd.format(value);

  static String usd(double value) => _usd.format(value);

  static String compact(double value) => _compact.format(value);

  static String percent(double value) =>
      '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';

  static String amount(double value, String symbol) {
    final digits = value >= 100 ? 2 : (value >= 1 ? 4 : 6);
    return '${value.toStringAsFixed(digits)} $symbol';
  }
}
