import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apex_trader/models/stock.dart';
import 'package:apex_trader/models/holding.dart';
import 'package:apex_trader/models/watchlist.dart';
import 'package:apex_trader/utils/formatter.dart';
import 'package:apex_trader/utils/decimal_utils.dart';

import 'package:apex_trader/services/storage_service.dart';
import 'package:apex_trader/providers/portfolio_provider.dart';
import 'package:apex_trader/providers/watchlist_provider.dart';

void main() {
  group('Stock Model Tests', () {
    test('Calculates change and percentage correctly', () {
      final stock = Stock(
        symbol: 'RELIANCE',
        companyName: 'Reliance Industries Ltd.',
        currentPrice: 3000.0,
        previousClose: 2900.0,
        dayHigh: 3050.0,
        dayLow: 2890.0,
        lastUpdated: DateTime.now(),
      );

      expect(stock.change, equals(100.0));
      expect(stock.changePercent, closeTo(3.448, 0.01));
    });

    test('Initial 10 stocks contain all required symbols', () {
      final stocks = Stock.initialStocks;
      expect(stocks.length, equals(10));
      final symbols = stocks.map((s) => s.symbol).toList();
      expect(symbols, containsAll([
        'RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK',
        'SBIN', 'ITC', 'LT', 'BHARTIARTL', 'AXISBANK'
      ]));
    });
  });

  group('Formatter Unit Tests', () {
    test('Formats currency with ₹ symbol and 2 decimal places', () {
      expect(Formatter.currency(2950.50), contains('2,950.50'));
      expect(Formatter.percentage(1.456), equals('+1.46%'));
      expect(Formatter.percentage(-0.82), equals('-0.82%'));
    });
  });

  group('DecimalUtils Unit Tests', () {
    test('Calculates weighted average cost in Decimal without float drift', () {
      final newAvg = DecimalUtils.calculateNewAverageCost(
        oldQty: 10,
        oldAvg: 100.0,
        newQtyAdded: 10,
        execPrice: 200.0,
      );
      expect(newAvg, equals(150.0));
    });

    test('Prevents 0.1 + 0.2 class floating point drift in multiply', () {
      final val = DecimalUtils.multiply(0.1, 3);
      expect(DecimalUtils.toDouble(val), equals(0.3));
    });
  });

  group('PortfolioProvider Execution & Validation Tests', () {
    late StorageService storageService;
    late PortfolioProvider portfolioProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storageService = await StorageService.getInstance();
      portfolioProvider = PortfolioProvider(storageService);
    });

    test('Initial wallet balance is ₹1,000,000.00', () {
      expect(portfolioProvider.walletBalance, equals(1000000.00));
    });

    test('Blocks Buy order if order value exceeds wallet balance', () {
      final error = portfolioProvider.validateBuyOrder(
        symbol: 'RELIANCE',
        quantity: 1000,
        ltp: 3000.00, // ₹3,000,000 > ₹1,000,000
      );

      expect(error, contains('Insufficient margin balance'));
    });

    test('Blocks Sell order if quantity exceeds held shares', () {
      final error = portfolioProvider.validateSellOrder(
        symbol: 'TCS',
        quantity: 5,
        ltp: 4000.00,
      );

      expect(error, contains('Cannot sell more than held'));
    });

    test('Executes Buy order correctly, updating wallet and holdings', () async {
      await portfolioProvider.executeBuyOrder(
        symbol: 'INFY',
        quantity: 10,
        ltp: 1800.00, // ₹18,000 total
      );

      expect(portfolioProvider.walletBalance, equals(982000.00));
      expect(portfolioProvider.getQuantityHeld('INFY'), equals(10));
      expect(portfolioProvider.holdings.length, equals(1));
      expect(portfolioProvider.orders.length, equals(1));
    });

    test('Executes Sell order correctly, updating wallet and removing holding when qty=0', () async {
      await portfolioProvider.executeBuyOrder(
        symbol: 'SBIN',
        quantity: 20,
        ltp: 800.00, // ₹16,000
      );

      await portfolioProvider.executeSellOrder(
        symbol: 'SBIN',
        quantity: 20,
        ltp: 850.00, // ₹17,000
      );

      expect(portfolioProvider.getQuantityHeld('SBIN'), equals(0));
      expect(portfolioProvider.holdings.length, equals(0));
      expect(portfolioProvider.walletBalance, equals(1001000.00)); // ₹1,000 gain
    });
  });

  group('WatchlistProvider Tests', () {
    late StorageService storage;
    late WatchlistProvider watchlistProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = await StorageService.getInstance();
      watchlistProvider = WatchlistProvider(storage);
    });

    test('Loads default watchlists', () {
      expect(watchlistProvider.watchlists.length, greaterThanOrEqualTo(1));
    });

    test('Adds and removes stocks from active watchlist', () async {
      final active = watchlistProvider.activeWatchlist!;
      final initialLength = active.symbols.length;

      await watchlistProvider.addStockToActiveWatchlist('LT');
      expect(watchlistProvider.activeWatchlist!.symbols, contains('LT'));

      await watchlistProvider.removeStockFromActiveWatchlist('LT');
      expect(watchlistProvider.activeWatchlist!.symbols.contains('LT'), isFalse);
    });
  });
}
