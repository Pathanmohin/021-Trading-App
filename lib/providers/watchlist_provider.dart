import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/watchlist.dart';
import '../services/storage_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<Watchlist> _watchlists = [];
  int _activeWatchlistIndex = 0;

  WatchlistProvider(this._storageService) {
    _loadWatchlists();
  }

  void _loadWatchlists() {
    _watchlists = List.from(_storageService.loadWatchlists());
    if (_watchlists.isEmpty) {
      _watchlists = List.from(Watchlist.defaultWatchlists);
    }
    _activeWatchlistIndex = 0;
    notifyListeners();
  }

  List<Watchlist> get watchlists => List.unmodifiable(_watchlists);
  int get activeIndex => _activeWatchlistIndex;

  Watchlist? get activeWatchlist {
    if (_watchlists.isEmpty) return null;
    if (_activeWatchlistIndex >= _watchlists.length) {
      _activeWatchlistIndex = 0;
    }
    return _watchlists[_activeWatchlistIndex];
  }

  void selectWatchlist(int index) {
    if (index >= 0 && index < _watchlists.length) {
      _activeWatchlistIndex = index;
      notifyListeners();
    }
  }

  bool isNameDuplicate(String name, {String? excludeId}) {
    final lower = name.trim().toLowerCase();
    return _watchlists.any((w) => w.id != excludeId && w.name.trim().toLowerCase() == lower);
  }

  Future<String?> createWatchlist(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return 'Watchlist name cannot be empty';
    }
    if (isNameDuplicate(trimmedName)) {
      return 'A watchlist named "$trimmedName" already exists';
    }

    final newWatchlist = Watchlist(
      id: const Uuid().v4(),
      name: trimmedName,
      symbols: ['RELIANCE', 'TCS', 'INFY'], // default starter symbols
    );

    _watchlists.add(newWatchlist);
    _activeWatchlistIndex = _watchlists.length - 1;
    await _save();
    notifyListeners();
    return null;
  }

  Future<String?> renameWatchlist(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      return 'Watchlist name cannot be empty';
    }
    if (isNameDuplicate(trimmed, excludeId: id)) {
      return 'A watchlist named "$trimmed" already exists';
    }

    final index = _watchlists.indexWhere((w) => w.id == id);
    if (index != -1) {
      _watchlists[index] = _watchlists[index].copyWith(name: trimmed);
      await _save();
      notifyListeners();
      return null;
    }
    return 'Watchlist not found';
  }

  Future<void> deleteWatchlist(String id) async {
    final index = _watchlists.indexWhere((w) => w.id == id);
    if (index != -1) {
      _watchlists.removeAt(index);

      // If all watchlists deleted, re-create a default starter watchlist
      if (_watchlists.isEmpty) {
        _watchlists = List.from(Watchlist.defaultWatchlists);
        _activeWatchlistIndex = 0;
      } else if (_activeWatchlistIndex >= _watchlists.length) {
        _activeWatchlistIndex = _watchlists.length - 1;
      }
      await _save();
      notifyListeners();
    }
  }

  Future<void> addStockToActiveWatchlist(String symbol) async {
    final active = activeWatchlist;
    if (active == null) return;
    if (active.symbols.contains(symbol)) return;

    final updatedSymbols = List<String>.from(active.symbols)..add(symbol);
    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);

    _watchlists[_activeWatchlistIndex] = updatedWatchlist;
    await _save();
    notifyListeners();
  }

  Future<void> removeStockFromActiveWatchlist(String symbol) async {
    final active = activeWatchlist;
    if (active == null) return;

    final updatedSymbols = List<String>.from(active.symbols)..remove(symbol);
    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);

    _watchlists[_activeWatchlistIndex] = updatedWatchlist;
    await _save();
    notifyListeners();
  }

  Future<void> reorderActiveWatchlist(int oldIndex, int newIndex) async {
    final active = activeWatchlist;
    if (active == null) return;

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final updatedSymbols = List<String>.from(active.symbols);
    final item = updatedSymbols.removeAt(oldIndex);
    updatedSymbols.insert(newIndex, item);

    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);
    _watchlists[_activeWatchlistIndex] = updatedWatchlist;
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    await _storageService.saveWatchlists(_watchlists);
  }
}
