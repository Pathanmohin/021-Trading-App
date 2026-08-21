import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/market_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/portfolio_provider.dart';
import 'services/market_feed_service.dart';
import 'services/storage_service.dart';
import 'screens/main_navigation_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage service
  final storageService = await StorageService.getInstance();
  final marketFeedService = MarketFeedService();

  runApp(ApexTraderApp(
    storageService: storageService,
    marketFeedService: marketFeedService,
  ));
}

class ApexTraderApp extends StatelessWidget {
  final StorageService storageService;
  final MarketFeedService marketFeedService;

  const ApexTraderApp({
    super.key,
    required this.storageService,
    required this.marketFeedService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MarketProvider>(
          create: (_) => MarketProvider(marketFeedService),
        ),
        ChangeNotifierProvider<WatchlistProvider>(
          create: (_) => WatchlistProvider(storageService),
        ),
        ChangeNotifierProvider<PortfolioProvider>(
          create: (_) => PortfolioProvider(storageService),
        ),
      ],
      child: MaterialApp(
        title: 'ApexTrader',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainNavigationScreen(),
      ),
    );
  }
}
