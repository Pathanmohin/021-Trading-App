import 'package:decimal/decimal.dart';

class DecimalUtils {
  static Decimal fromDouble(double value) {
    return Decimal.parse(value.toStringAsFixed(4));
  }

  static Decimal fromNum(num value) {
    return Decimal.parse(value.toString());
  }

  static Decimal parse(String value) {
    return Decimal.parse(value);
  }

  static double toDouble(Decimal decimal) {
    return decimal.toDouble();
  }

  static Decimal multiply(double price, int qty) {
    final priceDec = fromDouble(price);
    final qtyDec = Decimal.fromInt(qty);
    return priceDec * qtyDec;
  }

  /// Calculates new weighted average cost on Buy: (oldQty * oldAvg + qty * execPrice) / (oldQty + qty)
  static double calculateNewAverageCost({
    required int oldQty,
    required double oldAvg,
    required int newQtyAdded,
    required double execPrice,
  }) {
    final oldTotal = fromDouble(oldAvg) * Decimal.fromInt(oldQty);
    final newOrderValue = fromDouble(execPrice) * Decimal.fromInt(newQtyAdded);
    final combinedTotal = oldTotal + newOrderValue;
    final totalQty = Decimal.fromInt(oldQty + newQtyAdded);

    if (totalQty == Decimal.zero) return 0.0;

    // Use Rational for exact division then parse back to Decimal with 4 scale precision
    final rationalAvg = combinedTotal / totalQty;
    final decimalAvg = rationalAvg.toDecimal(scaleOnInfinitePrecision: 4);
    return decimalAvg.toDouble();
  }
}
