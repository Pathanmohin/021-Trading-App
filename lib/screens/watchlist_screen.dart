import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/stock.dart';
import '../models/watchlist.dart';
import '../providers/market_provider.dart';
import '../providers/watchlist_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stock_row_tile.dart';
import 'trade_ticket_screen.dart';

class WatchlistScreen extends StatefulWidget {
  final Function(String symbol)? onOpenTradeTicket;

  const WatchlistScreen({super.key, this.onOpenTradeTicket});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  bool _isReordering = false;

  void _showAddStockPicker(BuildContext context, Watchlist activeWatchlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer2<MarketProvider, WatchlistProvider>(
          builder: (context, market, watchlistProv, child) {
            final allStocks = market.allStocks;

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add to ${activeWatchlist.name}',
                        style: const TextStyle(
                          color: AppTheme.textMain,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: allStocks.length,
                      separatorBuilder: (_, __) => const Divider(color: AppTheme.cardBorder, height: 1),
                      itemBuilder: (context, index) {
                        final stock = allStocks[index];
                        final isAlreadyAdded = activeWatchlist.symbols.contains(stock.symbol);

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          title: Text(
                            stock.symbol,
                            style: const TextStyle(
                              color: AppTheme.textMain,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            stock.companyName,
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                          trailing: isAlreadyAdded
                              ? const Chip(
                                  label: Text('Added', style: TextStyle(fontSize: 11, color: AppTheme.secondary)),
                                  backgroundColor: AppTheme.surfaceLight,
                                  side: BorderSide(color: AppTheme.secondary),
                                )
                              : IconButton(
                                  icon: const Icon(Icons.add_circle, color: AppTheme.primary),
                                  onPressed: () {
                                    watchlistProv.addStockToActiveWatchlist(stock.symbol);
                                  },
                                ),
                          onTap: () {
                            if (!isAlreadyAdded) {
                              watchlistProv.addStockToActiveWatchlist(stock.symbol);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateWatchlistDialog(BuildContext context) {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('New Watchlist'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Watchlist Name (e.g., Banking, Tech)',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();
                    final err = await context.read<WatchlistProvider>().createWatchlist(name);
                    if (err != null) {
                      setState(() {
                        errorText = err;
                      });
                    } else if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showWatchlistOptionsBottomSheet(BuildContext context, Watchlist watchlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                watchlist.name,
                style: const TextStyle(
                  color: AppTheme.textMain,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.secondary),
                title: const Text('Rename Watchlist'),
                onTap: () {
                  Navigator.pop(context);
                  _showRenameDialog(context, watchlist);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: AppTheme.loss),
                title: const Text('Delete Watchlist', style: TextStyle(color: AppTheme.loss)),
                onTap: () {
                  Navigator.pop(context);
                  context.read<WatchlistProvider>().deleteWatchlist(watchlist.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRenameDialog(BuildContext context, Watchlist watchlist) {
    final controller = TextEditingController(text: watchlist.name);
    String? errorText;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Rename Watchlist'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Enter new name',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final newName = controller.text.trim();
                    final err = await context.read<WatchlistProvider>().renameWatchlist(watchlist.id, newName);
                    if (err != null) {
                      setState(() {
                        errorText = err;
                      });
                    } else if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<WatchlistProvider, MarketProvider>(
      builder: (context, watchlistProv, marketProv, child) {
        final watchlists = watchlistProv.watchlists;
        final activeWatchlist = watchlistProv.activeWatchlist;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              IconButton(
                icon: Icon(_isReordering ? Icons.done : Icons.swap_vert, color: AppTheme.secondary),
                tooltip: _isReordering ? 'Done Reordering' : 'Reorder Stocks',
                onPressed: () {
                  setState(() {
                    _isReordering = !_isReordering;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.add, color: AppTheme.textMain),
                tooltip: 'Create Watchlist',
                onPressed: () => _showCreateWatchlistDialog(context),
              ),
            ],
            bottom: watchlists.isNotEmpty
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(48),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: watchlists.length,
                        itemBuilder: (context, index) {
                          final wl = watchlists[index];
                          final isSelected = index == watchlistProv.activeIndex;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: InkWell(
                              onTap: () => watchlistProv.selectWatchlist(index),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.primary : AppTheme.surfaceLight,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.primary : AppTheme.cardBorder,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) ...[
                                      const Icon(Icons.check, size: 14, color: Colors.white),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      wl.name,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppTheme.textMuted,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (isSelected && watchlists.length > 1) ...[
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () => _showWatchlistOptionsBottomSheet(context, wl),
                                        child: const Icon(Icons.more_vert, size: 16, color: AppTheme.secondary),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                : null,
          ),
          floatingActionButton: activeWatchlist != null
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddStockPicker(context, activeWatchlist),
                  backgroundColor: AppTheme.primary,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Stocks'),
                )
              : null,
          body: activeWatchlist == null || activeWatchlist.symbols.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.list_alt_rounded,
                  title: 'Watchlist is Empty',
                  description: 'Add stocks from the 10 available Indian market leaders to track live prices in real time.',
                  actionLabel: 'Add Stock',
                  onAction: activeWatchlist != null
                      ? () => _showAddStockPicker(context, activeWatchlist)
                      : null,
                )
              : _isReordering
                  ? ReorderableListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: activeWatchlist.symbols.length,
                      onReorder: (oldIndex, newIndex) {
                        watchlistProv.reorderActiveWatchlist(oldIndex, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final symbol = activeWatchlist.symbols[index];
                        final stock = marketProv.getStock(symbol) ??
                            Stock(
                              symbol: symbol,
                              companyName: symbol,
                              currentPrice: 0.0,
                              previousClose: 0.0,
                              dayHigh: 0.0,
                              dayLow: 0.0,
                              lastUpdated: DateTime.now(),
                            );

                        return Container(
                          key: ValueKey('reorder_$symbol'),
                          color: AppTheme.surface,
                          child: StockRowTile(
                            stock: stock,
                            showReorderHandle: true,
                            trailingIcon: IconButton(
                              icon: const Icon(Icons.remove_circle, color: AppTheme.loss),
                              onPressed: () {
                                watchlistProv.removeStockFromActiveWatchlist(symbol);
                              },
                            ),
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: activeWatchlist.symbols.length,
                      itemBuilder: (context, index) {
                        final symbol = activeWatchlist.symbols[index];
                        final stock = marketProv.getStock(symbol) ??
                            Stock(
                              symbol: symbol,
                              companyName: symbol,
                              currentPrice: 0.0,
                              previousClose: 0.0,
                              dayHigh: 0.0,
                              dayLow: 0.0,
                              lastUpdated: DateTime.now(),
                            );

                        return Dismissible(
                          key: ValueKey('dismiss_$symbol'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: AppTheme.lossBg,
                            child: const Icon(Icons.delete, color: AppTheme.loss),
                          ),
                          onDismissed: (_) {
                            watchlistProv.removeStockFromActiveWatchlist(symbol);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removed $symbol from ${activeWatchlist.name}'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  textColor: AppTheme.secondary,
                                  onPressed: () {
                                    watchlistProv.addStockToActiveWatchlist(symbol);
                                  },
                                ),
                              ),
                            );
                          },
                          child: ValueListenableBuilder<Stock>(
                            valueListenable: marketProv.getNotifier(symbol) ?? ValueNotifier(stock),
                            builder: (context, updatedStock, child) {
                              return StockRowTile(
                                stock: updatedStock,
                                onTap: () {
                                  if (widget.onOpenTradeTicket != null) {
                                    widget.onOpenTradeTicket!(updatedStock.symbol);
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TradeTicketScreen(
                                          initialSymbol: updatedStock.symbol,
                                        ),
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
