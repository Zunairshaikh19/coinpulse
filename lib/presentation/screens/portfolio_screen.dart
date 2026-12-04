import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/trade.dart';
import '../state/market_controller.dart';
import '../state/portfolio_controller.dart';
import '../widgets/coin_avatar.dart';
import 'coin_detail_screen.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketController>();
    final portfolio = context.watch<PortfolioController>();

    final invested = portfolio.holdingsValue(market.byId);
    final total = invested + portfolio.cash;
    final cost = portfolio.costBasis();
    final pnl = invested - cost;
    final pnlPct = cost == 0 ? 0.0 : pnl / cost * 100;

    final holdings = portfolio.holdings
        .where((h) => market.byId(h.coinId) != null)
        .toList()
      ..sort((a, b) {
        final av = a.amount * market.byId(a.coinId)!.price;
        final bv = b.amount * market.byId(b.coinId)!.price;
        return bv.compareTo(av);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      body: market.loading && market.all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                _BalanceCard(total: total, pnl: pnl, pnlPct: pnlPct, cash: portfolio.cash),
                const SizedBox(height: 24),
                if (holdings.isNotEmpty) ...[
                  Text('Allocation', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 130,
                            height: 130,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 38,
                                sections: [
                                  for (final h in holdings)
                                    PieChartSectionData(
                                      value: h.amount * market.byId(h.coinId)!.price,
                                      color: market.byId(h.coinId)!.color,
                                      radius: 22,
                                      showTitle: false,
                                    ),
                                  if (portfolio.cash > 0)
                                    PieChartSectionData(
                                      value: portfolio.cash,
                                      color: AppColors.textMuted,
                                      radius: 22,
                                      showTitle: false,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final h in holdings)
                                  _Legend(
                                    color: market.byId(h.coinId)!.color,
                                    label: market.byId(h.coinId)!.symbol,
                                    pct: h.amount * market.byId(h.coinId)!.price / total * 100,
                                  ),
                                _Legend(
                                  color: AppColors.textMuted,
                                  label: 'USD',
                                  pct: portfolio.cash / total * 100,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Holdings', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  for (final h in holdings)
                    Builder(builder: (context) {
                      final coin = market.byId(h.coinId)!;
                      final value = h.amount * coin.price;
                      final gain = value - h.costBasis;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => Navigator.of(context).push(CoinDetailScreen.route(coin.id)),
                        leading: CoinAvatar(symbol: coin.symbol, color: coin.color),
                        title: Text(coin.name, style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text(Fmt.amount(h.amount, coin.symbol),
                            style: Theme.of(context).textTheme.bodySmall),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Fmt.usd(value), style: Theme.of(context).textTheme.titleMedium),
                            Text(
                              '${gain >= 0 ? '+' : '-'}${Fmt.usd(gain.abs())}',
                              style: TextStyle(color: AppColors.change(gain), fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
                if (portfolio.trades.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  for (final t in portfolio.trades.take(10))
                    _TradeRow(trade: t, symbol: market.byId(t.coinId)?.symbol ?? '?'),
                ],
              ],
            ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.total,
    required this.pnl,
    required this.pnlPct,
    required this.cash,
  });

  final double total;
  final double pnl;
  final double pnlPct;
  final double cash;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6C5CE7), Color(0xFF3B2FA8), Color(0xFF1E1A4D)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total balance',
              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(end: total),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              Fmt.usd(v),
              style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${pnl >= 0 ? '+' : '-'}${Fmt.usd(pnl.abs())}  (${Fmt.percent(pnlPct)})',
                  style: TextStyle(
                    color: pnl >= 0 ? const Color(0xFF7CF5A8) : const Color(0xFFFF9C9C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const Spacer(),
              Text('Cash ${Fmt.usd(cash)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.pct});

  final Color color;
  final String label;
  final double pct;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('${pct.toStringAsFixed(1)}%',
              style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _TradeRow extends StatelessWidget {
  const _TradeRow({required this.trade, required this.symbol});

  final Trade trade;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final buy = trade.side == TradeSide.buy;
    final color = buy ? AppColors.gain : AppColors.loss;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(buy ? Icons.south_west_rounded : Icons.north_east_rounded, color: color),
      ),
      title: Text('${buy ? 'Bought' : 'Sold'} $symbol'),
      subtitle: Text(DateFormat('MMM d, HH:mm').format(trade.timestamp),
          style: Theme.of(context).textTheme.bodySmall),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('${buy ? '-' : '+'}${Fmt.usd(trade.total)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(Fmt.amount(trade.amount, symbol), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
