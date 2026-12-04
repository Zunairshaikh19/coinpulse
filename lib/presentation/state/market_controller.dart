import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/models/coin.dart';
import '../../data/repositories/market_repository.dart';

enum MarketSort {
  marketCap('Market cap'),
  gainers('Top gainers'),
  losers('Top losers'),
  price('Price');

  const MarketSort(this.label);
  final String label;
}

/// Owns live market data, search, sorting and the watchlist.
class MarketController extends ChangeNotifier {
  MarketController(this._repository);

  final MarketRepository _repository;
  StreamSubscription<List<Coin>>? _ticker;

  List<Coin> _coins = const [];
  bool _loading = true;
  String? _error;
  String _query = '';
  MarketSort _sort = MarketSort.marketCap;
  final Set<String> _watchlist = {'bitcoin', 'ethereum', 'solana'};

  bool get loading => _loading;
  String? get error => _error;
  String get query => _query;
  MarketSort get sort => _sort;
  List<Coin> get all => _coins;

  List<Coin> get visible {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? [..._coins]
        : _coins
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.symbol.toLowerCase().contains(q))
            .toList();
    filtered.sort(switch (_sort) {
      MarketSort.marketCap => (a, b) => b.marketCap.compareTo(a.marketCap),
      MarketSort.gainers => (a, b) => b.change24h.compareTo(a.change24h),
      MarketSort.losers => (a, b) => a.change24h.compareTo(b.change24h),
      MarketSort.price => (a, b) => b.price.compareTo(a.price),
    });
    return filtered;
  }

  List<Coin> get watchlist =>
      _coins.where((c) => _watchlist.contains(c.id)).toList();

  Coin? byId(String id) {
    for (final c in _coins) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool isWatched(String id) => _watchlist.contains(id);

  double get totalMarketCap =>
      _coins.fold(0, (sum, c) => sum + c.marketCap);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _coins = await _repository.fetchCoins();
      _ticker?.cancel();
      _ticker = _repository.watchPrices(_coins).listen((next) {
        _coins = next;
        notifyListeners();
      });
    } catch (e) {
      _error = 'Could not load market data.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<double>> history(Coin coin, ChartRange range) =>
      _repository.fetchHistory(coin, range);

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void setSort(MarketSort value) {
    _sort = value;
    notifyListeners();
  }

  void toggleWatch(String id) {
    _watchlist.contains(id) ? _watchlist.remove(id) : _watchlist.add(id);
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
