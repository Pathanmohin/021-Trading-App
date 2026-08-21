import 'dart:math';

enum TickDirection { up, down, flat }

class Stock {
  final String symbol;
  final String companyName;
  final double currentPrice;
  final double previousClose;
  final double dayHigh;
  final double dayLow;
  final TickDirection lastDirection;
  final DateTime lastUpdated;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.currentPrice,
    required this.previousClose,
    required this.dayHigh,
    required this.dayLow,
    this.lastDirection = TickDirection.flat,
    required this.lastUpdated,
  });

  double get change => currentPrice - previousClose;

  double get changePercent {
    if (previousClose == 0) return 0.0;
    return (change / previousClose) * 100;
  }

  Stock copyWith({
    String? symbol,
    String? companyName,
    double? currentPrice,
    double? previousClose,
    double? dayHigh,
    double? dayLow,
    TickDirection? lastDirection,
    DateTime? lastUpdated,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      currentPrice: currentPrice ?? this.currentPrice,
      previousClose: previousClose ?? this.previousClose,
      dayHigh: dayHigh ?? this.dayHigh,
      dayLow: dayLow ?? this.dayLow,
      lastDirection: lastDirection ?? this.lastDirection,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'companyName': companyName,
        'currentPrice': currentPrice,
        'previousClose': previousClose,
        'dayHigh': dayHigh,
        'dayLow': dayLow,
        'lastDirection': lastDirection.name,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      symbol: json['symbol'] as String,
      companyName: json['companyName'] as String,
      currentPrice: (json['currentPrice'] as num).toDouble(),
      previousClose: (json['previousClose'] as num).toDouble(),
      dayHigh: (json['dayHigh'] as num).toDouble(),
      dayLow: (json['dayLow'] as num).toDouble(),
      lastDirection: TickDirection.values.firstWhere(
        (e) => e.name == json['lastDirection'],
        orElse: () => TickDirection.flat,
      ),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  static List<Stock> get initialStocks {
    final now = DateTime.now();
    return [
      Stock(
        symbol: 'RELIANCE',
        companyName: 'Reliance Industries Ltd.',
        currentPrice: 2950.00,
        previousClose: 2930.00,
        dayHigh: 2965.50,
        dayLow: 2920.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'TCS',
        companyName: 'Tata Consultancy Services Ltd.',
        currentPrice: 4120.00,
        previousClose: 4150.00,
        dayHigh: 4180.00,
        dayLow: 4100.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'INFY',
        companyName: 'Infosys Limited',
        currentPrice: 1840.00,
        previousClose: 1825.00,
        dayHigh: 1855.00,
        dayLow: 1820.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'HDFCBANK',
        companyName: 'HDFC Bank Limited',
        currentPrice: 1620.00,
        previousClose: 1628.00,
        dayHigh: 1640.00,
        dayLow: 1612.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'ICICIBANK',
        companyName: 'ICICI Bank Limited',
        currentPrice: 1210.00,
        previousClose: 1198.00,
        dayHigh: 1218.00,
        dayLow: 1195.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'SBIN',
        companyName: 'State Bank of India',
        currentPrice: 840.00,
        previousClose: 835.00,
        dayHigh: 846.00,
        dayLow: 832.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'ITC',
        companyName: 'ITC Limited',
        currentPrice: 490.00,
        previousClose: 488.00,
        dayHigh: 494.00,
        dayLow: 486.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'LT',
        companyName: 'Larsen & Toubro Ltd.',
        currentPrice: 3650.00,
        previousClose: 3620.00,
        dayHigh: 3680.00,
        dayLow: 3610.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'BHARTIARTL',
        companyName: 'Bharti Airtel Limited',
        currentPrice: 1450.00,
        previousClose: 1462.00,
        dayHigh: 1475.00,
        dayLow: 1442.00,
        lastUpdated: now,
      ),
      Stock(
        symbol: 'AXISBANK',
        companyName: 'Axis Bank Limited',
        currentPrice: 1180.00,
        previousClose: 1175.00,
        dayHigh: 1190.00,
        dayLow: 1170.00,
        lastUpdated: now,
      ),
    ];
  }
}
