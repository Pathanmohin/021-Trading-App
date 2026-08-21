import 'package:intl/intl.dart';

class Formatter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'en_IN');
  static final NumberFormat _integerFormat = NumberFormat('#,##0', 'en_IN');

  /// Formats currency: e.g. ₹2,950.00
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Formats signed currency: e.g. +₹150.00 or -₹42.50
  static String signedCurrency(double amount) {
    final prefix = amount > 0 ? '+' : (amount < 0 ? '-' : '');
    return '$prefix${_currencyFormat.format(amount.abs())}';
  }

  /// Formats plain number to 2 decimal places: 2950.00
  static String number(double value) {
    return _numberFormat.format(value);
  }

  /// Formats integer numbers: 1,500
  static String integer(int value) {
    return _integerFormat.format(value);
  }

  /// Formats percentage: e.g. +1.45% or -0.80%
  static String percentage(double percent) {
    final prefix = percent > 0 ? '+' : (percent < 0 ? '-' : '');
    return '$prefix${percent.abs().toStringAsFixed(2)}%';
  }

  /// Formats timestamp for orders: e.g. 21 Aug, 01:45 PM
  static String timestamp(DateTime dateTime) {
    return DateFormat('dd MMM, hh:mm a').format(dateTime);
  }
}
