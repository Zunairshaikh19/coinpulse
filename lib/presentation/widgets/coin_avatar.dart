import 'package:material_ui/material_ui.dart';

/// Brand-neutral coin badge: tinted circle with the ticker's first letter.
class CoinAvatar extends StatelessWidget {
  const CoinAvatar({super.key, required this.symbol, required this.color, this.size = 42});

  final String symbol;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.12)],
        ),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        symbol.substring(0, 1),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
