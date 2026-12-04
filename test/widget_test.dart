import 'package:coinpulse/app.dart';
import 'package:coinpulse/data/models/coin.dart';
import 'package:coinpulse/data/repositories/market_repository.dart';
import 'package:coinpulse/presentation/state/portfolio_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PortfolioController', () {
    late Coin btc;

    setUp(() async {
      final coins = await MockMarketRepository().fetchCoins();
      btc = coins.firstWhere((c) => c.id == 'bitcoin');
    });

    test('buy deducts cash and adds holding', () {
      final p = PortfolioController(startingCash: 1000);
      final before = p.holdingFor('bitcoin')!.amount;
      p.buy(btc, 500);
      expect(p.cash, closeTo(500, 1e-6));
      expect(p.holdingFor('bitcoin')!.amount, closeTo(before + 500 / btc.price, 1e-9));
    });

    test('cannot buy more than cash balance', () {
      final p = PortfolioController(startingCash: 100);
      expect(() => p.buy(btc, 200), throwsA(isA<TradeException>()));
    });

    test('selling the full position removes it', () {
      final p = PortfolioController();
      final value = p.holdingFor('bitcoin')!.amount * btc.price;
      p.sell(btc, value);
      expect(p.holdingFor('bitcoin'), isNull);
    });
  });

  test('history ends at current price', () async {
    final repo = MockMarketRepository();
    final btc = (await repo.fetchCoins()).first;
    for (final r in ChartRange.values) {
      final h = await repo.fetchHistory(btc, r);
      expect(h.length, r.points);
      expect(h.last, closeTo(btc.price, 1e-6));
    }
  });

  testWidgets('markets screen shows coins after loading', (tester) async {
    await tester.pumpWidget(
      CoinPulseApp(repository: MockMarketRepository(tick: const Duration(days: 1))),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Markets'), findsWidgets);
    expect(find.text('Bitcoin'), findsOneWidget);
  });
}
