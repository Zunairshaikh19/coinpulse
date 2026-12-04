import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/coin.dart';
import '../../data/models/trade.dart';
import '../state/market_controller.dart';
import '../state/portfolio_controller.dart';
import 'coin_avatar.dart';

Future<void> showTradeSheet(BuildContext context, Coin coin, {TradeSide initial = TradeSide.buy}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => TradeSheet(coinId: coin.id, initialSide: initial),
  );
}

class TradeSheet extends StatefulWidget {
  const TradeSheet({super.key, required this.coinId, this.initialSide = TradeSide.buy});

  final String coinId;
  final TradeSide initialSide;

  @override
  State<TradeSheet> createState() => _TradeSheetState();
}

class _TradeSheetState extends State<TradeSheet> {
  late TradeSide _side = widget.initialSide;
  String _input = '';
  String? _error;

  double get _usd => double.tryParse(_input) ?? 0;

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      if (key == '<') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (key == '.') {
        if (!_input.contains('.')) _input = _input.isEmpty ? '0.' : '$_input.';
      } else {
        final decimals = _input.contains('.') ? _input.split('.').last.length : 0;
        if (decimals < 2 && _input.length < 9) {
          _input = _input == '0' ? key : '$_input$key';
        }
      }
    });
  }

  void _setFraction(double maxUsd, double fraction) {
    setState(() {
      _error = null;
      _input = (maxUsd * fraction).floorToDouble().toStringAsFixed(0);
      if (fraction == 1) _input = (maxUsd - 0.005).clamp(0, double.infinity).toStringAsFixed(2);
    });
  }

  void _submit(Coin coin, PortfolioController portfolio) {
    try {
      _side == TradeSide.buy ? portfolio.buy(coin, _usd) : portfolio.sell(coin, _usd);
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_side == TradeSide.buy ? 'Bought' : 'Sold'} '
            '${Fmt.amount(_usd / coin.price, coin.symbol)} for ${Fmt.usd(_usd)}',
          ),
        ),
      );
    } on TradeException catch (e) {
      HapticFeedback.heavyImpact();
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final coin = context.select<MarketController, Coin?>((m) => m.byId(widget.coinId));
    final portfolio = context.watch<PortfolioController>();
    if (coin == null) return const SizedBox.shrink();

    final holding = portfolio.holdingFor(coin.id);
    final maxUsd = _side == TradeSide.buy
        ? portfolio.cash
        : (holding?.amount ?? 0) * coin.price;
    final accent = _side == TradeSide.buy ? AppColors.gain : AppColors.loss;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CoinAvatar(symbol: coin.symbol, color: coin.color, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_side == TradeSide.buy ? 'Buy' : 'Sell'} ${coin.name}',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('1 ${coin.symbol} = ${Fmt.price(coin.price)}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedButton<TradeSide>(
              segments: const [
                ButtonSegment(value: TradeSide.buy, label: Text('Buy')),
                ButtonSegment(value: TradeSide.sell, label: Text('Sell')),
              ],
              selected: {_side},
              showSelectedIcon: false,
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? accent.withValues(alpha: 0.18) : null,
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? accent : AppColors.textSecondary,
                ),
              ),
              onSelectionChanged: (s) => setState(() {
                _side = s.first;
                _input = '';
                _error = null;
              }),
            ),
            const SizedBox(height: 24),
            Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                      color: _input.isEmpty ? AppColors.textMuted : AppColors.textPrimary,
                    ),
                child: Text('\$${_input.isEmpty ? '0' : _input}'),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '≈ ${Fmt.amount(_usd / coin.price, coin.symbol)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _error ?? 'Available: ${Fmt.usd(maxUsd)}',
                  key: ValueKey(_error),
                  style: TextStyle(
                    color: _error != null ? AppColors.loss : AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final f in const [0.25, 0.5, 0.75, 1.0])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 40),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: maxUsd <= 0 ? null : () => _setFraction(maxUsd, f),
                        child: Text(
                          f == 1 ? 'Max' : '${(f * 100).toInt()}%',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _Keypad(onKey: _press),
            const SizedBox(height: 12),
            SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _usd > 0 ? () => _submit(coin, portfolio) : null,
                child: Text(
                  '${_side == TradeSide.buy ? 'Buy' : 'Sell'} ${coin.symbol}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  static const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '<'];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.4,
      children: [
        for (final k in _keys)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onKey(k),
            child: Center(
              child: k == '<'
                  ? const Icon(Icons.backspace_outlined, color: AppColors.textSecondary, size: 22)
                  : Text(k, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}
