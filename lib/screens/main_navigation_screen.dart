import 'package:flutter/material.dart';
import '../models/order_record.dart';
import '../utils/app_theme.dart';
import 'watchlist_screen.dart';
import 'live_market_screen.dart';
import 'trade_ticket_screen.dart';
import 'holdings_screen.dart';
import 'order_history_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  String _selectedSymbolForTicket = 'RELIANCE';

  void _openTicketForStock(String symbol) {
    setState(() {
      _selectedSymbolForTicket = symbol;
      _currentIndex = 2; // Switch to Trade Ticket tab
    });
  }

  void _openHoldingsTab() {
    setState(() {
      _currentIndex = 3; // Switch to Holdings tab
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      WatchlistScreen(onOpenTradeTicket: _openTicketForStock),
      LiveMarketScreen(onOpenTradeTicket: _openTicketForStock),
      TradeTicketScreen(
        key: ValueKey('ticket_$_selectedSymbolForTicket'),
        initialSymbol: _selectedSymbolForTicket,
        initialSide: OrderType.buy,
        onOpenHoldings: _openHoldingsTab,
      ),
      HoldingsScreen(onOpenTradeTicket: _openTicketForStock),
      const OrderHistoryScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outline),
            activeIcon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_outlined),
            activeIcon: Icon(Icons.show_chart),
            label: 'Live Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horizontal_circle_outlined),
            activeIcon: Icon(Icons.swap_horizontal_circle),
            label: 'Trade Ticket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline),
            activeIcon: Icon(Icons.pie_chart),
            label: 'Holdings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
