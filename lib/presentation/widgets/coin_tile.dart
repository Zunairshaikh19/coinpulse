import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/coin.dart';
import 'change_chip.dart';
import 'coin_avatar.dart';
import 'flash_price.dart';
import 'sparkline.dart';

class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin, this.rank, this.onTap, this.trailing});

  final Coin coin;
  final int? rank;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (rank != null)
              SizedBox(
                width: 22,
                child: Text(
                  '$rank',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            Hero(
              tag: 'avatar-${coin.id}',
              child: CoinAvatar(symbol: coin.symbol, color: coin.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(coin.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(coin.symbol, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: SizedBox(
                height: 32,
                child: Sparkline(
                  data: coin.sparkline,
                  color: AppColors.change(coin.change24h),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FlashPrice(
                  price: coin.price,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 4),
                ChangeChip(change: coin.change24h),
              ],
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
