import 'dart:async';
import 'dart:math';
import '../models/stock.dart';

enum MarketSpeed {
  normal,  // ~1-2 ticks/sec (every 600ms)
  fast,    // ~10 ticks/sec (every 100ms)
  stress,  // 50+ ticks/sec (every 18ms)
}

class PriceTick {
  final Stock updatedStock;
  final double previousPrice;
  final TickDirection direction;
  final DateTime timestamp;

  PriceTick({
    required this.updatedStock,
    required this.previousPrice,
    required this.direction,
    required this.timestamp,
  });
}

class MarketFeedService {
  final Random _random = Random();
  final StreamController<PriceTick> _tickController = StreamController<PriceTick>.broadcast();
  final StreamController<double> _tickRateController = StreamController<double>.broadcast();

  final Map<String, Stock> _stocksMap = {};
  Timer? _timer;
  bool _isPaused = false;
  MarketSpeed _speed = MarketSpeed.normal;
  
  int _tickCounter = 0;
  DateTime _lastTickRateCalc = DateTime.now();
  double _currentTicksPerSecond = 0.0;

  MarketFeedService() {
    for (final stock in Stock.initialStocks) {
      _stocksMap[stock.symbol] = stock;
    }
    _startTimer();
  }

  Stream<PriceTick> get tickStream => _tickController.stream;
  Stream<double> get tickRateStream => _tickRateController.stream;

  Map<String, Stock> get currentStocks => Map.unmodifiable(_stocksMap);
  Stock? getStock(String symbol) => _stocksMap[symbol];
  MarketSpeed get speed => _speed;
  bool get isPaused => _isPaused;
  double get currentTicksPerSecond => _currentTicksPerSecond;

  void setSpeed(MarketSpeed newSpeed) {
    if (_speed == newSpeed) return;
    _speed = newSpeed;
    _restartTimer();
  }

  void togglePause() {
    _isPaused = !_isPaused;
    if (_isPaused) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!_isPaused) {
      _startTimer();
    }
  }

  int get _intervalMs {
    switch (_speed) {
      case MarketSpeed.normal:
        return 600; // ~1.6 ticks/sec
      case MarketSpeed.fast:
        return 100; // 10 ticks/sec
      case MarketSpeed.stress:
        return 16;  // ~60 ticks/sec (Stress test mode)
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(milliseconds: _intervalMs), (_) {
      _generateTick();
    });
  }

  void _generateTick() {
    if (_stocksMap.isEmpty) return;

    // Pick 1 or more stocks to tick
    final symbols = _stocksMap.keys.toList();
    final countToTick = _speed == MarketSpeed.stress ? 2 : 1;

    for (int i = 0; i < countToTick; i++) {
      final symbol = symbols[_random.nextInt(symbols.length)];
      final currentStock = _stocksMap[symbol]!;
      
      // Calculate realistic random walk percentage shift: -0.4% to +0.4%
      final changePercent = (_random.nextDouble() - 0.495) * 0.008; 
      final oldPrice = currentStock.currentPrice;
      double newPrice = oldPrice * (1 + changePercent);
      
      // Ensure 2 decimal places precision and positive price
      newPrice = (newPrice * 100).roundToDouble() / 100;
      if (newPrice < 1.0) newPrice = oldPrice;

      final TickDirection direction;
      if (newPrice > oldPrice) {
        direction = TickDirection.up;
      } else if (newPrice < oldPrice) {
        direction = TickDirection.down;
      } else {
        direction = TickDirection.flat;
      }

      final newHigh = max(currentStock.dayHigh, newPrice);
      final newLow = min(currentStock.dayLow, newPrice);
      final now = DateTime.now();

      final updatedStock = currentStock.copyWith(
        currentPrice: newPrice,
        dayHigh: newHigh,
        dayLow: newLow,
        lastDirection: direction,
        lastUpdated: now,
      );

      _stocksMap[symbol] = updatedStock;

      final tick = PriceTick(
        updatedStock: updatedStock,
        previousPrice: oldPrice,
        direction: direction,
        timestamp: now,
      );

      if (!_tickController.isClosed) {
        _tickController.add(tick);
      }
    }

    _tickCounter += countToTick;
    final elapsed = DateTime.now().difference(_lastTickRateCalc).inMilliseconds;
    if (elapsed >= 1000) {
      _currentTicksPerSecond = (_tickCounter * 1000.0) / elapsed;
      _tickCounter = 0;
      _lastTickRateCalc = DateTime.now();
      if (!_tickRateController.isClosed) {
        _tickRateController.add(_currentTicksPerSecond);
      }
    }
  }

  void dispose() {
    _timer?.cancel();
    _tickController.close();
    _tickRateController.close();
  }
}
