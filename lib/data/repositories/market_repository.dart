import 'dart:async';
import 'dart:math';

import '../mock/mock_coins.dart';
import '../models/coin.dart';

/// Abstraction over the price source. Swap [MockMarketRepository] for a
/// REST/WebSocket implementation (e.g. CoinGecko) without touching the UI.
abstract interface class MarketRepository {
  Future<List<Coin>> fetchCoins();

  /// Emits a fresh snapshot of all coins on every simulated tick.
  Stream<List<Coin>> watchPrices(List<Coin> initial);

  Future<List<double>> fetchHistory(Coin coin, ChartRange range);
}

class MockMarketRepository implements MarketRepository {
  MockMarketRepository({this.tick = const Duration(seconds: 2), int? seed})
      : _random = Random(seed);

  final Duration tick;
  final Random _random;

  @override
  Future<List<Coin>> fetchCoins() async {
    // Simulate network latency so loading states are visible.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return [
      for (final s in mockCoins)
        Coin(
          id: s.id,
          name: s.name,
          symbol: s.symbol,
          price: s.price,
          change24h: s.change,
          marketCap: s.marketCap,
          volume24h: s.volume,
          circulatingSupply: s.supply,
          color: s.color,
          description: s.description,
          sparkline: _walk(
            seed: s.id.hashCode,
            points: 32,
            end: s.price,
            drift: s.change / 100,
            volatility: 0.012,
          ),
        ),
    ];
  }

  @override
  Stream<List<Coin>> watchPrices(List<Coin> initial) {
    var current = initial;
    return Stream.periodic(tick, (_) {
      current = [
        for (final c in current) _nudge(c),
      ];
      return current;
    });
  }

  @override
  Future<List<double>> fetchHistory(Coin coin, ChartRange range) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final (drift, vol) = switch (range) {
      ChartRange.hour => (coin.change24h / 2400, 0.002),
      ChartRange.day => (coin.change24h / 100, 0.006),
      ChartRange.week => (coin.change24h / 30, 0.015),
      ChartRange.month => (coin.change24h / 12, 0.025),
      ChartRange.year => (coin.change24h / 4, 0.04),
    };
    return _walk(
      seed: Object.hash(coin.id, range),
      points: range.points,
      end: coin.price,
      drift: drift,
      volatility: vol,
    );
  }

  Coin _nudge(Coin c) {
    // Small random move, roughly +-0.35% per tick.
    final pct = (_random.nextDouble() - 0.5) * 0.007;
    final price = c.price * (1 + pct);
    final change = c.change24h + pct * 100;
    final spark = [...c.sparkline.skip(1), price];
    return c.copyWith(price: price, change24h: change, sparkline: spark);
  }

  /// Deterministic random walk that ends exactly at [end].
  static List<double> _walk({
    required int seed,
    required int points,
    required double end,
    required double drift,
    required double volatility,
  }) {
    final rnd = Random(seed);
    final start = end / (1 + drift);
    final out = <double>[start];
    for (var i = 1; i < points; i++) {
      final trend = (end - start) / points;
      final noise = (rnd.nextDouble() - 0.5) * 2 * volatility * start;
      out.add(max(out.last + trend + noise, start * 0.05));
    }
    // Shift the tail so the last point matches the live price.
    final offset = end - out.last;
    return [
      for (var i = 0; i < out.length; i++) out[i] + offset * (i / (points - 1)),
    ];
  }
}
