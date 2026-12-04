import 'package:material_ui/material_ui.dart';

/// Chart ranges shown on the coin detail screen.
enum ChartRange {
  hour('1H', 60),
  day('1D', 96),
  week('1W', 84),
  month('1M', 90),
  year('1Y', 120);

  const ChartRange(this.label, this.points);
  final String label;
  final int points;
}

@immutable
class Coin {
  const Coin({
    required this.id,
    required this.name,
    required this.symbol,
    required this.price,
    required this.change24h,
    required this.marketCap,
    required this.volume24h,
    required this.circulatingSupply,
    required this.color,
    required this.description,
    required this.sparkline,
  });

  final String id;
  final String name;
  final String symbol;
  final double price;
  final double change24h;
  final double marketCap;
  final double volume24h;
  final double circulatingSupply;
  final Color color;
  final String description;

  /// Last 24h of prices, used for list sparklines.
  final List<double> sparkline;

  bool get isUp => change24h >= 0;

  Coin copyWith({double? price, double? change24h, List<double>? sparkline}) {
    return Coin(
      id: id,
      name: name,
      symbol: symbol,
      price: price ?? this.price,
      change24h: change24h ?? this.change24h,
      marketCap: marketCap * ((price ?? this.price) / this.price),
      volume24h: volume24h,
      circulatingSupply: circulatingSupply,
      color: color,
      description: description,
      sparkline: sparkline ?? this.sparkline,
    );
  }
}
