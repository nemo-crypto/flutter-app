import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/market_models.dart';
import 'market_format.dart';

class MarketChart extends StatefulWidget {
  const MarketChart({
    super.key,
    required this.candles,
    required this.precision,
  });

  final List<MarketCandle> candles;
  final int precision;

  @override
  State<MarketChart> createState() => _MarketChartState();
}

class _MarketChartState extends State<MarketChart> {
  int? _selected;

  void _inspect(double x, double width) {
    final plotWidth = width - _CandlePainter.axisWidth;
    if (plotWidth <= 0) return;
    final index = (x / plotWidth * widget.candles.length).floor().clamp(
      0,
      widget.candles.length - 1,
    );
    if (_selected != index) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final candle = widget.candles[_selected ?? widget.candles.length - 1];
    final time = candle.opensAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => MouseRegion(
            onHover: (event) =>
                _inspect(event.localPosition.dx, constraints.maxWidth),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) =>
                  _inspect(details.localPosition.dx, constraints.maxWidth),
              onHorizontalDragUpdate: (details) =>
                  _inspect(details.localPosition.dx, constraints.maxWidth),
              child: CustomPaint(
                size: Size(constraints.maxWidth, 194),
                painter: _CandlePainter(
                  candles: widget.candles,
                  selected: _selected,
                  rising: moveColor(context, 1),
                  falling: moveColor(context, -1),
                  axis: colors.outlineVariant,
                  textColor: colors.onSurfaceVariant,
                  precision: widget.precision,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${time.month}/${time.day} ${marketTime(time)} UTC',
          key: const Key('market-candle-time'),
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final (label, value) in [
              ('O', candle.open),
              ('H', candle.high),
              ('L', candle.low),
              ('C', candle.close),
            ])
              Text(
                '$label ${marketPrice(value, widget.precision)}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ],
    );
  }
}

class _CandlePainter extends CustomPainter {
  const _CandlePainter({
    required this.candles,
    required this.selected,
    required this.rising,
    required this.falling,
    required this.axis,
    required this.textColor,
    required this.precision,
  });

  static const axisWidth = 70.0;
  final List<MarketCandle> candles;
  final int? selected;
  final Color rising;
  final Color falling;
  final Color axis;
  final Color textColor;
  final int precision;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - axisWidth;
    if (width <= 0) return;
    final bottom = size.height - 12;
    const top = 12.0;
    final min = candles.map((candle) => candle.low).reduce(math.min);
    final max = candles.map((candle) => candle.high).reduce(math.max);
    double yFor(double value) =>
        top + (max - value) / (max - min) * (bottom - top);
    final step = width / candles.length;
    final bodyWidth = math.min(8.0, step * .66);
    final paint = Paint();
    for (var i = 0; i <= 3; i++) {
      final price = max - (max - min) * i / 3;
      final y = yFor(price);
      canvas.drawLine(Offset(0, y), Offset(width, y), paint..color = axis);
      final label = TextPainter(
        text: TextSpan(
          text: marketPrice(price, precision),
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: axisWidth - 4);
      label.paint(canvas, Offset(width + 5, y - label.height / 2));
      label.dispose();
    }
    if (selected case final index?) {
      final x = (index + .5) * step;
      canvas.drawLine(
        Offset(x, top),
        Offset(x, bottom),
        paint..color = textColor,
      );
    }
    for (final (index, candle) in candles.indexed) {
      final x = (index + .5) * step;
      final y = yFor(math.max(candle.open, candle.close));
      final tail = yFor(math.min(candle.open, candle.close));
      paint.color = candle.close >= candle.open ? rising : falling;
      canvas.drawLine(
        Offset(x, yFor(candle.high)),
        Offset(x, yFor(candle.low)),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(x - bodyWidth / 2, y, bodyWidth, math.max(1.4, tail - y)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CandlePainter oldDelegate) =>
      candles != oldDelegate.candles ||
      selected != oldDelegate.selected ||
      rising != oldDelegate.rising ||
      falling != oldDelegate.falling ||
      axis != oldDelegate.axis ||
      textColor != oldDelegate.textColor ||
      precision != oldDelegate.precision;
}
