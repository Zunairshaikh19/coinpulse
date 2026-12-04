import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';

/// Price label that briefly flashes green/red when the value ticks.
class FlashPrice extends StatefulWidget {
  const FlashPrice({super.key, required this.price, this.style});

  final double price;
  final TextStyle? style;

  @override
  State<FlashPrice> createState() => _FlashPriceState();
}

class _FlashPriceState extends State<FlashPrice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Color _flash = Colors.transparent;

  @override
  void didUpdateWidget(covariant FlashPrice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.price != oldWidget.price) {
      _flash = widget.price > oldWidget.price ? AppColors.gain : AppColors.loss;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style ?? Theme.of(context).textTheme.titleMedium!;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_controller.value);
        final color = _controller.isAnimating
            ? Color.lerp(_flash, base.color ?? AppColors.textPrimary, t)
            : base.color;
        return Text(
          Fmt.price(widget.price),
          style: base.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}
