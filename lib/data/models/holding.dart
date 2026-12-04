import 'package:material_ui/material_ui.dart';

@immutable
class Holding {
  const Holding({
    required this.coinId,
    required this.amount,
    required this.avgBuyPrice,
  });

  final String coinId;
  final double amount;
  final double avgBuyPrice;

  double get costBasis => amount * avgBuyPrice;

  Holding copyWith({double? amount, double? avgBuyPrice}) => Holding(
        coinId: coinId,
        amount: amount ?? this.amount,
        avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
      );
}
