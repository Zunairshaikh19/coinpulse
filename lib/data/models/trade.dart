import 'package:material_ui/material_ui.dart';

enum TradeSide { buy, sell }

@immutable
class Trade {
  const Trade({
    required this.coinId,
    required this.side,
    required this.amount,
    required this.price,
    required this.timestamp,
  });

  final String coinId;
  final TradeSide side;
  final double amount;
  final double price;
  final DateTime timestamp;

  double get total => amount * price;
}
