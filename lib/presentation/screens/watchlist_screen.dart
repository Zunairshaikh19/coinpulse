import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../state/market_controller.dart';
import '../widgets/coin_tile.dart';
import 'coin_detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketController>();
    final coins = market.watchlist;

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: coins.isEmpty
          ? const _EmptyWatchlist()
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: coins.length,
              itemBuilder: (context, i) {
                final coin = coins[i];
                return Dismissible(
                  key: ValueKey(coin.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: AppColors.loss.withValues(alpha: 0.15),
                    child: const Icon(Icons.star_outline_rounded, color: AppColors.loss),
                  ),
                  onDismissed: (_) {
                    market.toggleWatch(coin.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${coin.symbol} removed from watchlist'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => market.toggleWatch(coin.id),
                        ),
                      ),
                    );
                  },
                  child: CoinTile(
                    coin: coin,
                    onTap: () => Navigator.of(context).push(CoinDetailScreen.route(coin.id)),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded, size: 40, color: AppColors.primarySoft),
            ),
            const SizedBox(height: 16),
            Text('Your watchlist is empty', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Tap the star on any coin to keep an eye on it here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
