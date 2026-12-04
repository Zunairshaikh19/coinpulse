import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/coin.dart';
import '../../data/models/trade.dart';
import '../state/market_controller.dart';
import '../state/portfolio_controller.dart';
import '../widgets/change_chip.dart';
import '../widgets/coin_avatar.dart';
import '../widgets/flash_price.dart';
import '../widgets/price_chart.dart';
import '../widgets/trade_sheet.dart';

class CoinDetailScreen extends StatefulWidget {
  const CoinDetailScreen({super.key, required this.coinId});

  final String coinId;

  static Route<void> route(String coinId) =>
      MaterialPageRoute(builder: (_) => CoinDetailScreen(coinId: coinId));

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  ChartRange _range = ChartRange.day;
  Future<List<double>>? _history;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _history ??= _load();
  }

  Future<List<double>> _load() {
    final market = context.read<MarketController>();
    return market.history(market.byId(widget.coinId)!, _range);
  }

  void _select(ChartRange r) {
    if (r == _range) return;
    setState(() {
      _range = r;
      _history = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketController>();
    final coin = market.byId(widget.coinId);
    if (coin == null) return const Scaffold();
    final watched = market.isWatched(coin.id);
    final holding = context.watch<PortfolioController>().holdingFor(coin.id);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: 'avatar-${coin.id}',
              child: CoinAvatar(symbol: coin.symbol, color: coin.color, size: 30),
            ),
            const SizedBox(width: 10),
            Text(coin.name),
          ],
        ),
        actions: [
          IconButton(
            tooltip: watched ? 'Remove from watchlist' : 'Add to watchlist',
            onPressed: () => market.toggleWatch(coin.id),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
              child: Icon(
                watched ? Icons.star_rounded : Icons.star_border_rounded,
                key: ValueKey(watched),
                color: watched ? const Color(0xFFFFC542) : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          FlashPrice(price: coin.price, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 6),
          Row(
            children: [
              ChangeChip(change: coin.change24h),
              const SizedBox(width: 8),
              Text('Last 24h', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: FutureBuilder<List<double>>(
              future: _history,
              builder: (context, snap) {
                final data = snap.data;
                if (data == null) {
                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                }
                final up = data.last >= data.first;
                return PriceChart(data: data, color: up ? AppColors.gain : AppColors.loss);
              },
            ),
          ),
          const SizedBox(height: 16),
          _RangeSelector(selected: _range, onSelected: _select),
          const SizedBox(height: 24),
          if (holding != null) ...[
            _PositionCard(coin: coin, amount: holding.amount, avg: holding.avgBuyPrice),
            const SizedBox(height: 16),
          ],
          _StatsGrid(coin: coin),
          const SizedBox(height: 24),
          Text('About ${coin.name}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            coin.description,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: _TradeButton(
                  label: 'Sell',
                  color: AppColors.loss,
                  onTap: () => showTradeSheet(context, coin, initial: TradeSide.sell),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TradeButton(
                  label: 'Buy',
                  color: AppColors.gain,
                  onTap: () => showTradeSheet(context, coin),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.selected, required this.onSelected});

  final ChartRange selected;
  final ValueChanged<ChartRange> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final r in ChartRange.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: r == selected ? AppColors.surfaceHigh : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    r.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: r == selected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.coin, required this.amount, required this.avg});

  final Coin coin;
  final double amount;
  final double avg;

  @override
  Widget build(BuildContext context) {
    final value = amount * coin.price;
    final pnl = value - amount * avg;
    final pnlPct = pnl / (amount * avg) * 100;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your position', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(Fmt.usd(value), style: Theme.of(context).textTheme.titleLarge),
                  Text(Fmt.amount(amount, coin.symbol),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('P&L', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(
                  '${pnl >= 0 ? '+' : '-'}${Fmt.usd(pnl.abs())}',
                  style: TextStyle(
                    color: AppColors.change(pnl),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(Fmt.percent(pnlPct),
                    style: TextStyle(color: AppColors.change(pnl), fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('Market cap', Fmt.compact(coin.marketCap)),
      ('Volume 24h', Fmt.compact(coin.volume24h)),
      ('Circulating', '${Fmt.compact(coin.circulatingSupply).replaceAll(r'$', '')} ${coin.symbol}'),
      ('Vol / Cap', '${(coin.volume24h / coin.marketCap * 100).toStringAsFixed(2)}%'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        for (final (label, value) in stats)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value, style: Theme.of(context).textTheme.titleMedium),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TradeButton extends StatelessWidget {
  const _TradeButton({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}
