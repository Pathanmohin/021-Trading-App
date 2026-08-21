import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../services/market_feed_service.dart';
import '../utils/app_theme.dart';
import '../widgets/stock_row_tile.dart';
import 'trade_ticket_screen.dart';

class LiveMarketScreen extends StatelessWidget {
  final Function(String symbol)? onOpenTradeTicket;

  const LiveMarketScreen({super.key, this.onOpenTradeTicket});

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketProvider>(
      builder: (context, marketProv, child) {
        final feedService = marketProv.feedService;
        final stocks = marketProv.allStocks;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Market Overview'),
                StreamBuilder<double>(
                  stream: feedService.tickRateStream,
                  initialData: feedService.currentTicksPerSecond,
                  builder: (context, snapshot) {
                    final tps = snapshot.data ?? 0.0;
                    return Text(
                      'Live Feed: ${tps.toStringAsFixed(1)} ticks/sec',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.gain,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(
                  feedService.isPaused ? Icons.play_arrow : Icons.pause,
                  color: feedService.isPaused ? AppTheme.gain : AppTheme.secondary,
                ),
                tooltip: feedService.isPaused ? 'Resume Feed' : 'Pause Feed',
                onPressed: () {
                  feedService.togglePause();
                  marketProv.notifyListeners();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Debug Tick Rate Configuration Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppTheme.surfaceLight,
                child: Row(
                  children: [
                    const Icon(Icons.speed, size: 18, color: AppTheme.secondary),
                    const SizedBox(width: 8),
                    const Text(
                      'Tick Speed:',
                      style: TextStyle(
                        color: AppTheme.textMain,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildSpeedChip(
                              context,
                              feedService,
                              MarketSpeed.normal,
                              'Normal (1.6/s)',
                            ),
                            const SizedBox(width: 6),
                            _buildSpeedChip(
                              context,
                              feedService,
                              MarketSpeed.fast,
                              'Fast (10/s)',
                            ),
                            const SizedBox(width: 6),
                            _buildSpeedChip(
                              context,
                              feedService,
                              MarketSpeed.stress,
                              '🔥 Stress (50+/s)',
                              isStress: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Stock List View
              Expanded(
                child: ListView.builder(
                  itemCount: stocks.length,
                  itemBuilder: (context, index) {
                    final stock = stocks[index];
                    final notifier = marketProv.getNotifier(stock.symbol);

                    return ValueListenableBuilder<Stock>(
                      valueListenable: notifier ?? ValueNotifier(stock),
                      builder: (context, updatedStock, child) {
                        return StockRowTile(
                          stock: updatedStock,
                          onTap: () {
                            if (onOpenTradeTicket != null) {
                              onOpenTradeTicket!(updatedStock.symbol);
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
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpeedChip(
    BuildContext context,
    MarketFeedService feedService,
    MarketSpeed speed,
    String label, {
    bool isStress = false,
  }) {
    final isSelected = feedService.speed == speed;
    final color = isStress ? AppTheme.loss : AppTheme.secondary;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.25),
      backgroundColor: AppTheme.surface,
      labelStyle: TextStyle(
        color: isSelected ? (isStress ? AppTheme.loss : AppTheme.secondary) : AppTheme.textMuted,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      side: BorderSide(
        color: isSelected ? color : AppTheme.cardBorder,
        width: isSelected ? 1.5 : 1,
      ),
      onSelected: (_) {
        feedService.setSpeed(speed);
        context.read<MarketProvider>().notifyListeners();
      },
    );
  }
}
