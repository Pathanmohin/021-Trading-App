import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/holding.dart';
import '../models/order_record.dart';
import '../models/stock.dart';
import '../services/storage_service.dart';
import '../utils/decimal_utils.dart';


enum HoldingSortOption {
  pnlDesc,
  symbolAsc,
  valueDesc,
}

class PortfolioProvider extends ChangeNotifier {
  final StorageService _storageService;
  
  double _walletBalance = StorageService.defaultInitialBalance;
  List<Holding> _holdings = [];
  List<OrderRecord> _orders = [];
  HoldingSortOption _sortOption = HoldingSortOption.pnlDesc;

  PortfolioProvider(this._storageService) {
    _loadState();
  }

  void _loadState() {
    _walletBalance = _storageService.loadWalletBalance();
    _holdings = List.from(_storageService.loadHoldings());
    _orders = List.from(_storageService.loadOrders());
    notifyListeners();
  }

  double get walletBalance => _walletBalance;
  List<Holding> get holdings => List.unmodifiable(_holdings);
  List<OrderRecord> get orders => List.unmodifiable(_orders);
  HoldingSortOption get sortOption => _sortOption;

  void setSortOption(HoldingSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  Holding? getHoldingForSymbol(String symbol) {
    final index = _holdings.indexWhere((h) => h.symbol == symbol);
    if (index != -1) return _holdings[index];
    return null;
  }

  int getQuantityHeld(String symbol) {
    return getHoldingForSymbol(symbol)?.quantity ?? 0;
  }

  // --- Order Execution ---
  
  /// Validates Buy order. Returns null if valid, or error message string if invalid.
  String? validateBuyOrder({
    required String symbol,
    required int quantity,
    required double ltp,
  }) {
    if (quantity <= 0) {
      return 'Quantity must be greater than 0';
    }
    final orderValue = DecimalUtils.toDouble(DecimalUtils.multiply(ltp, quantity));
    if (orderValue > _walletBalance) {
      final shortfall = orderValue - _walletBalance;
      return 'Insufficient margin balance. Needed: ₹${orderValue.toStringAsFixed(2)}, Available: ₹${_walletBalance.toStringAsFixed(2)} (Shortfall: ₹${shortfall.toStringAsFixed(2)})';
    }
    return null;
  }

  /// Validates Sell order. Returns null if valid, or error message string if invalid.
  String? validateSellOrder({
    required String symbol,
    required int quantity,
    required double ltp,
  }) {
    if (quantity <= 0) {
      return 'Quantity must be greater than 0';
    }
    final heldQty = getQuantityHeld(symbol);
    if (heldQty == 0) {
      return 'Cannot sell more than held. You hold 0 shares of $symbol';
    }
    if (quantity > heldQty) {
      return 'Cannot sell more than held. You hold $heldQty shares of $symbol';
    }
    return null;
  }

  /// Executes Buy order
  Future<OrderRecord> executeBuyOrder({
    required String symbol,
    required int quantity,
    required double ltp,
  }) async {
    final validationError = validateBuyOrder(symbol: symbol, quantity: quantity, ltp: ltp);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final orderValueDec = DecimalUtils.multiply(ltp, quantity);
    final walletDec = DecimalUtils.fromDouble(_walletBalance);
    _walletBalance = DecimalUtils.toDouble(walletDec - orderValueDec);

    // Update holdings
    final existingHoldingIndex = _holdings.indexWhere((h) => h.symbol == symbol);
    if (existingHoldingIndex != -1) {
      final existing = _holdings[existingHoldingIndex];
      final newAvgPrice = DecimalUtils.calculateNewAverageCost(
        oldQty: existing.quantity,
        oldAvg: existing.avgPrice,
        newQtyAdded: quantity,
        execPrice: ltp,
      );

      _holdings[existingHoldingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
        avgPrice: newAvgPrice,
      );
    } else {
      _holdings.add(Holding(
        symbol: symbol,
        quantity: quantity,
        avgPrice: ltp,
      ));
    }

    // Record order
    final order = OrderRecord(
      id: const Uuid().v4(),
      symbol: symbol,
      type: OrderType.buy,
      quantity: quantity,
      executionPrice: ltp,
      totalAmount: DecimalUtils.toDouble(orderValueDec),
      timestamp: DateTime.now(),
    );

    _orders.insert(0, order);

    await _saveState();
    notifyListeners();
    return order;
  }

  /// Executes Sell order
  Future<OrderRecord> executeSellOrder({
    required String symbol,
    required int quantity,
    required double ltp,
  }) async {
    final validationError = validateSellOrder(symbol: symbol, quantity: quantity, ltp: ltp);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final orderValueDec = DecimalUtils.multiply(ltp, quantity);
    final walletDec = DecimalUtils.fromDouble(_walletBalance);
    _walletBalance = DecimalUtils.toDouble(walletDec + orderValueDec);

    // Update holdings
    final existingHoldingIndex = _holdings.indexWhere((h) => h.symbol == symbol);
    if (existingHoldingIndex != -1) {
      final existing = _holdings[existingHoldingIndex];
      final newQty = existing.quantity - quantity;

      if (newQty <= 0) {
        _holdings.removeAt(existingHoldingIndex);
      } else {
        // Average price remains unchanged on partial sell
        _holdings[existingHoldingIndex] = existing.copyWith(quantity: newQty);
      }
    }

    // Record order
    final order = OrderRecord(
      id: const Uuid().v4(),
      symbol: symbol,
      type: OrderType.sell,
      quantity: quantity,
      executionPrice: ltp,
      totalAmount: DecimalUtils.toDouble(orderValueDec),
      timestamp: DateTime.now(),
    );

    _orders.insert(0, order);

    await _saveState();
    notifyListeners();
    return order;
  }

  /// Sorts holdings based on current market prices
  List<Holding> getSortedHoldings(Map<String, Stock> currentStocks) {
    final list = List<Holding>.from(_holdings);

    list.sort((a, b) {
      final stockA = currentStocks[a.symbol];
      final stockB = currentStocks[b.symbol];
      
      final ltpA = stockA?.currentPrice ?? a.avgPrice;
      final ltpB = stockB?.currentPrice ?? b.avgPrice;

      final valA = DecimalUtils.toDouble(DecimalUtils.multiply(ltpA, a.quantity));
      final valB = DecimalUtils.toDouble(DecimalUtils.multiply(ltpB, b.quantity));

      final pnlA = valA - a.totalInvested;
      final pnlB = valB - b.totalInvested;

      switch (_sortOption) {
        case HoldingSortOption.pnlDesc:
          return pnlB.compareTo(pnlA);
        case HoldingSortOption.symbolAsc:
          return a.symbol.compareTo(b.symbol);
        case HoldingSortOption.valueDesc:
          return valB.compareTo(valA);
      }
    });

    return list;
  }

  // --- Aggregate Portfolio Statistics ---

  double getTotalInvested() {
    var sum = DecimalUtils.fromDouble(0.0);
    for (final h in _holdings) {
      sum += DecimalUtils.multiply(h.avgPrice, h.quantity);
    }
    return DecimalUtils.toDouble(sum);
  }

  double getCurrentValue(Map<String, Stock> currentStocks) {
    var sum = DecimalUtils.fromDouble(0.0);
    for (final h in _holdings) {
      final ltp = currentStocks[h.symbol]?.currentPrice ?? h.avgPrice;
      sum += DecimalUtils.multiply(ltp, h.quantity);
    }
    return DecimalUtils.toDouble(sum);
  }

  double getTotalPnL(Map<String, Stock> currentStocks) {
    final currValDec = DecimalUtils.fromDouble(getCurrentValue(currentStocks));
    final investedDec = DecimalUtils.fromDouble(getTotalInvested());
    return DecimalUtils.toDouble(currValDec - investedDec);
  }

  double getTotalPnLPercent(Map<String, Stock> currentStocks) {
    final invested = getTotalInvested();
    if (invested <= 0) return 0.0;
    return (getTotalPnL(currentStocks) / invested) * 100;
  }

  Future<void> resetWalletBalance() async {
    _walletBalance = StorageService.defaultInitialBalance;
    await _storageService.saveWalletBalance(_walletBalance);
    notifyListeners();
  }

  Future<void> _saveState() async {
    await _storageService.savePortfolioState(
      walletBalance: _walletBalance,
      holdings: _holdings,
      orders: _orders,
    );
  }
}
