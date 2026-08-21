class Holding {
  final String symbol;
  final int quantity;
  final double avgPrice;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgPrice,
  });

  double get totalInvested => quantity * avgPrice;

  Holding copyWith({
    String? symbol,
    int? quantity,
    double? avgPrice,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      avgPrice: avgPrice ?? this.avgPrice,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgPrice': avgPrice,
      };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      avgPrice: (json['avgPrice'] as num).toDouble(),
    );
  }
}
