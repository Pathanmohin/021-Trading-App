enum OrderType { buy, sell }

class OrderRecord {
  final String id;
  final String symbol;
  final OrderType type;
  final int quantity;
  final double executionPrice;
  final double totalAmount;
  final DateTime timestamp;

  const OrderRecord({
    required this.id,
    required this.symbol,
    required this.type,
    required this.quantity,
    required this.executionPrice,
    required this.totalAmount,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'type': type.name,
        'quantity': quantity,
        'executionPrice': executionPrice,
        'totalAmount': totalAmount,
        'timestamp': timestamp.toIso8601String(),
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    return OrderRecord(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      type: json['type'] == 'buy' ? OrderType.buy : OrderType.sell,
      quantity: json['quantity'] as int,
      executionPrice: (json['executionPrice'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
