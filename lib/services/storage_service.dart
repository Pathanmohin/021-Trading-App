import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watchlist.dart';
import '../models/holding.dart';
import '../models/order_record.dart';

class StorageService {
  static const String _keyWatchlists = 'apex_watchlists';
  static const String _keyWalletBalance = 'apex_wallet_balance';
  static const String _keyHoldings = 'apex_holdings';
  static const String _keyOrderHistory = 'apex_order_history';
  static const double defaultInitialBalance = 1000000.0; // ₹10,000,000 / ₹10 Lakhs

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- Watchlists ---
  List<Watchlist> loadWatchlists() {
    final jsonString = _prefs.getString(_keyWatchlists);
    if (jsonString == null || jsonString.isEmpty) {
      return Watchlist.defaultWatchlists;
    }
    try {
      final List<dynamic> list = jsonDecode(jsonString);
      return list.map((item) => Watchlist.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return Watchlist.defaultWatchlists;
    }
  }

  Future<bool> saveWatchlists(List<Watchlist> watchlists) async {
    final jsonList = watchlists.map((w) => w.toJson()).toList();
    return await _prefs.setString(_keyWatchlists, jsonEncode(jsonList));
  }

  // --- Wallet Balance ---
  double loadWalletBalance() {
    return _prefs.getDouble(_keyWalletBalance) ?? defaultInitialBalance;
  }

  Future<bool> saveWalletBalance(double balance) async {
    return await _prefs.setDouble(_keyWalletBalance, balance);
  }

  // --- Holdings ---
  List<Holding> loadHoldings() {
    final jsonString = _prefs.getString(_keyHoldings);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> list = jsonDecode(jsonString);
      return list.map((item) => Holding.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveHoldings(List<Holding> holdings) async {
    final jsonList = holdings.map((h) => h.toJson()).toList();
    return await _prefs.setString(_keyHoldings, jsonEncode(jsonList));
  }

  // --- Order History ---
  List<OrderRecord> loadOrders() {
    final jsonString = _prefs.getString(_keyOrderHistory);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> list = jsonDecode(jsonString);
      return list.map((item) => OrderRecord.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveOrders(List<OrderRecord> orders) async {
    final jsonList = orders.map((o) => o.toJson()).toList();
    return await _prefs.setString(_keyOrderHistory, jsonEncode(jsonList));
  }

  /// Atomic flush of complete portfolio state (balance + holdings + orders)
  Future<bool> savePortfolioState({
    required double walletBalance,
    required List<Holding> holdings,
    required List<OrderRecord> orders,
  }) async {
    final holdingsJson = jsonEncode(holdings.map((h) => h.toJson()).toList());
    final ordersJson = jsonEncode(orders.map((o) => o.toJson()).toList());

    final res1 = await _prefs.setDouble(_keyWalletBalance, walletBalance);
    final res2 = await _prefs.setString(_keyHoldings, holdingsJson);
    final res3 = await _prefs.setString(_keyOrderHistory, ordersJson);
    return res1 && res2 && res3;
  }

  // Reset all state for clean demo/testing
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
