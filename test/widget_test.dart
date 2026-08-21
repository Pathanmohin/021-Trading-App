import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apex_trader/main.dart';
import 'package:apex_trader/services/market_feed_service.dart';
import 'package:apex_trader/services/storage_service.dart';

void main() {
  testWidgets('ApexTraderApp renders navigation tabs smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.getInstance();
    final marketFeedService = MarketFeedService();

    await tester.pumpWidget(ApexTraderApp(
      storageService: storageService,
      marketFeedService: marketFeedService,
    ));

    // Verify main app title bar or tabs
    expect(find.text('Watchlists'), findsOneWidget);
    expect(find.text('Live Market'), findsOneWidget);
    expect(find.text('Holdings'), findsOneWidget);

    marketFeedService.dispose();
  });
}
