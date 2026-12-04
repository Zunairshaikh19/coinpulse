import 'package:material_ui/material_ui.dart';

import '../../data/models/coin.dart';
import '../../data/models/holding.dart';
import '../../data/models/trade.dart';

class TradeException implements Exception {
  const TradeException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Paper-trading wallet: USD cash, holdings and trade history.
class PortfolioController extends ChangeNotifier {
  PortfolioController({double startingCash = 10000}) : _cash = startingCash {
    // A couple of starter positions so the portfolio screen isn't empty.
    _holdings['bitcoin'] =
        const Holding(coinId: 'bitcoin', amount: 0.042, avgBuyPrice: 91200);
    _holdings['ethereum'] =
        const Holding(coinId: 'ethereum', amount: 1.35, avgBuyPrice: 3380);
    _holdings['solana'] =
        const Holding(coinId: 'solana', amount: 12, avgBuyPrice: 196.5);
  }

  double _cash;
  final Map<String, Holding> _holdings = {};
  final List<Trade> _trades = [];

  double get cash => _cash;
  List<Holding> get holdings => _holdings.values.toList();
  List<Trade> get trades => List.unmodifiable(_trades.reversed);
  Holding? holdingFor(String coinId) => _holdings[coinId];

  double holdingsValue(Coin? Function(String id) lookup) {
    var total = 0.0;
    for (final h in _holdings.values) {
      final coin = lookup(h.coinId);
      if (coin != null) total += h.amount * coin.price;
    }
    return total;
  }

  double costBasis() =>
      _holdings.values.fold(0, (sum, h) => sum + h.costBasis);

  /// Buy [usd] worth of [coin] at the current price.
  void buy(Coin coin, double usd) {
    if (usd <= 0) throw const TradeException('Enter an amount above \$0.');
    if (usd > _cash + 1e-9) {
      throw const TradeException('Not enough USD balance.');
    }
    final amount = usd / coin.price;
    final existing = _holdings[coin.id];
    if (existing == null) {
      _holdings[coin.id] =
          Holding(coinId: coin.id, amount: amount, avgBuyPrice: coin.price);
    } else {
      final newAmount = existing.amount + amount;
      final newAvg = (existing.costBasis + usd) / newAmount;
      _holdings[coin.id] =
          existing.copyWith(amount: newAmount, avgBuyPrice: newAvg);
    }
    _cash -= usd;
    _record(coin, TradeSide.buy, amount);
  }

  /// Sell [usd] worth of [coin] at the current price.
  void sell(Coin coin, double usd) {
    final existing = _holdings[coin.id];
    if (usd <= 0) throw const TradeException('Enter an amount above \$0.');
    if (existing == null) {
      throw TradeException('You don\'t hold any ${coin.symbol}.');
    }
    final amount = usd / coin.price;
    if (amount > existing.amount + 1e-12) {
      throw TradeException('You only have ${existing.amount} ${coin.symbol}.');
    }
    final left = existing.amount - amount;
    if (left < 1e-10) {
      _holdings.remove(coin.id);
    } else {
      _holdings[coin.id] = existing.copyWith(amount: left);
    }
    _cash += usd;
    _record(coin, TradeSide.sell, amount);
  }

  void _record(Coin coin, TradeSide side, double amount) {
    _trades.add(Trade(
      coinId: coin.id,
      side: side,
      amount: amount,
      price: coin.price,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }
}
