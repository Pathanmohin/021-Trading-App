import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/holding.dart';
import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../providers/portfolio_provider.dart';
import '../utils/app_theme.dart';
import '../utils/decimal_utils.dart';
import '../utils/formatter.dart';

import '../widgets/empty_state_widget.dart';
import '../widgets/price_change_chip.dart';
import '../widgets/tick_flash_cell.dart';
import 'trade_ticket_screen.dart';

class HoldingsScreen extends StatelessWidget {
  final Function(String symbol)? onOpenTradeTicket;

  const HoldingsScreen({super.key, this.onOpenTradeTicket});

  @override
  Widget build(BuildContext context) {
    return Consumer2<PortfolioProvider, MarketProvider>(
      builder: (context, portfolioProv, marketProv, child) {
        final currentStocks = marketProv.stocks;
        final sortedHoldings = portfolioProv.getSortedHoldings(currentStocks);

        final totalInvested = portfolioProv.getTotalInvested();
        final currentValue = portfolioProv.getCurrentValue(currentStocks);
        final totalPnL = portfolioProv.getTotalPnL(currentStocks);
        final totalPnLPercent = portfolioProv.getTotalPnLPercent(currentStocks);

        final isTotalGain = totalPnL >= 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Portfolio Holdings'),
            actions: [
              PopupMenuButton<HoldingSortOption>(
                icon: const Icon(Icons.sort, color: AppTheme.secondary),
                tooltip: 'Sort Holdings',
                color: AppTheme.surfaceLight,
                initialValue: portfolioProv.sortOption,
                onSelected: (option) {
                  portfolioProv.setSortOption(option);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: HoldingSortOption.pnlDesc,
                    child: Text('Sort by P&L (High to Low)'),
                  ),
                  const PopupMenuItem(
                    value: HoldingSortOption.valueDesc,
                    child: Text('Sort by Current Value'),
                  ),
                  const PopupMenuItem(
                    value: HoldingSortOption.symbolAsc,
                    child: Text('Sort by Symbol (A-Z)'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              // Portfolio Aggregate Summary Card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.surface,
                      AppTheme.surfaceLight,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL PORTFOLIO VALUE',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatter.currency(currentValue),
                      style: const TextStyle(
                        color: AppTheme.textMain,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: AppTheme.cardBorder, height: 1),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Invested',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatter.currency(totalInvested),
                              style: const TextStyle(
                                color: AppTheme.textMain,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Total P&L',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  Formatter.signedCurrency(totalPnL),
                                  style: TextStyle(
                                    color: isTotalGain ? AppTheme.gain : AppTheme.loss,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                PriceChangeChip(
                                  change: totalPnL,
                                  changePercent: totalPnLPercent,
                                  showAbsoluteChange: false,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Holdings Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'POSITIONS (${sortedHoldings.length})',
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'Sorted by: ${_getSortLabel(portfolioProv.sortOption)}',
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Holdings List or Empty State
              Expanded(
                child: sortedHoldings.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'No Active Holdings',
                        description: 'Placing market Buy orders will add stock positions to your live P&L portfolio.',
                      )
                    : ListView.builder(
                        itemCount: sortedHoldings.length,
                        itemBuilder: (context, index) {
                          final holding = sortedHoldings[index];
                          final stock = currentStocks[holding.symbol];
                          final ltp = stock?.currentPrice ?? holding.avgPrice;
                          final holdingValueDec = DecimalUtils.multiply(ltp, holding.quantity);
                          final holdingValue = DecimalUtils.toDouble(holdingValueDec);
                          final investedDec = DecimalUtils.multiply(holding.avgPrice, holding.quantity);
                          final pnlDec = holdingValueDec - investedDec;
                          final pnl = DecimalUtils.toDouble(pnlDec);
                          final pnlPercent = holding.totalInvested > 0
                              ? (pnl / holding.totalInvested) * 100
                              : 0.0;

                          return Container(
                            key: ValueKey('holding_${holding.symbol}'),
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: Material(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  if (onOpenTradeTicket != null) {
                                    onOpenTradeTicket!(holding.symbol);
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TradeTicketScreen(
                                          initialSymbol: holding.symbol,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: TickFlashCell(
                                  stock: stock ??
                                      Stock(
                                        symbol: holding.symbol,
                                        companyName: holding.symbol,
                                        currentPrice: ltp,
                                        previousClose: ltp,
                                        dayHigh: ltp,
                                        dayLow: ltp,
                                        lastUpdated: DateTime.now(),
                                      ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        // Row 1: Symbol, Quantity & Live Value
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  holding.symbol,
                                                  style: const TextStyle(
                                                    color: AppTheme.textMain,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${holding.quantity} Shares',
                                                  style: const TextStyle(
                                                    color: AppTheme.textMuted,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  Formatter.currency(holdingValue),
                                                  style: const TextStyle(
                                                    color: AppTheme.textMain,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Row(
                                                  children: [
                                                    Text(
                                                      'LTP: ${Formatter.currency(ltp)}',
                                                      style: const TextStyle(
                                                        color: AppTheme.textMuted,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        const Divider(color: AppTheme.cardBorder, height: 1),
                                        const SizedBox(height: 12),
                                        // Row 2: Avg Price & Live P&L
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Avg: ${Formatter.currency(holding.avgPrice)}',
                                              style: const TextStyle(
                                                color: AppTheme.textMuted,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  'P&L: ',
                                                  style: const TextStyle(
                                                    color: AppTheme.textMuted,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                Text(
                                                  Formatter.signedCurrency(pnl),
                                                  style: TextStyle(
                                                    color: pnl >= 0 ? AppTheme.gain : AppTheme.loss,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                PriceChangeChip(
                                                  change: pnl,
                                                  changePercent: pnlPercent,
                                                  showAbsoluteChange: false,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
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

  String _getSortLabel(HoldingSortOption option) {
    switch (option) {
      case HoldingSortOption.pnlDesc:
        return 'P&L (High -> Low)';
      case HoldingSortOption.valueDesc:
        return 'Value';
      case HoldingSortOption.symbolAsc:
        return 'Symbol (A-Z)';
    }
  }
}
