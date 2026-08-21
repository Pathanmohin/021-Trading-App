import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/stock.dart';
import '../services/market_feed_service.dart';

class MarketProvider extends ChangeNotifier {
  final MarketFeedService _feedService;
  StreamSubscription<PriceTick>? _subscription;

  final Map<String, Stock> _stocks = {};
  final Map<String, ValueNotifier<Stock>> _stockNotifiers = {};

  MarketProvider(this._feedService) {
    _init();
  }

  void _init() {
    _stocks.addAll(_feedService.currentStocks);
    for (final entry in _stocks.entries) {
      _stockNotifiers[entry.key] = ValueNotifier<Stock>(entry.value);
    }

    _subscription = _feedService.tickStream.listen((tick) {
      final updated = tick.updatedStock;
      _stocks[updated.symbol] = updated;
      
      if (_stockNotifiers.containsKey(updated.symbol)) {
        _stockNotifiers[updated.symbol]!.value = updated;
      }
      notifyListeners();
    });
  }

  Map<String, Stock> get stocks => Map.unmodifiable(_stocks);
  MarketFeedService get feedService => _feedService;

  Stock? getStock(String symbol) => _stocks[symbol];

  ValueNotifier<Stock>? getNotifier(String symbol) {
    return _stockNotifiers[symbol];
  }

  List<Stock> get allStocks => _stocks.values.toList();

  @override
  void dispose() {
    _subscription?.cancel();
    for (final notifier in _stockNotifiers.values) {
      notifier.dispose();
    }
    super.dispose();
  }
}
