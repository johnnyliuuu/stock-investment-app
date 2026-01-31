import 'package:flutter/material.dart';
import '../../domain/entities/stock.dart';

class StockChart extends StatelessWidget {
  final List<CandleData> data;

  const StockChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('無資料'));
    }

    return CustomPaint(
      painter: _ChartPainter(
        data: data,
        positiveColor: Colors.green,
        negativeColor: Colors.red,
        gridColor: Colors.grey.withOpacity(0.2),
      ),
      size: Size.infinite,
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<CandleData> data;
  final Color positiveColor;
  final Color negativeColor;
  final Color gridColor;

  _ChartPainter({
    required this.data,
    required this.positiveColor,
    required this.negativeColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final padding = 8.0;
    final chartWidth = size.width - padding * 2;
    final chartHeight = size.height - padding * 2;

    // 計算價格範圍
    double minPrice = double.infinity;
    double maxPrice = double.negativeInfinity;
    for (final candle in data) {
      if (candle.low < minPrice) minPrice = candle.low;
      if (candle.high > maxPrice) maxPrice = candle.high;
    }
    final priceRange = maxPrice - minPrice;
    if (priceRange == 0) return;

    // 繪製網格
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = padding + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }

    // 繪製 K 線
    final candleWidth = chartWidth / data.length;
    final bodyWidth = candleWidth * 0.6;

    for (int i = 0; i < data.length; i++) {
      final candle = data[i];
      final isGreen = candle.isGreen;
      final color = isGreen ? positiveColor : negativeColor;

      final x = padding + candleWidth * i + candleWidth / 2;

      // 計算 Y 座標（價格越高 Y 越小）
      double priceToY(double price) {
        return padding + chartHeight - ((price - minPrice) / priceRange * chartHeight);
      }

      final highY = priceToY(candle.high);
      final lowY = priceToY(candle.low);
      final openY = priceToY(candle.open);
      final closeY = priceToY(candle.close);

      // 繪製影線
      final wickPaint = Paint()
        ..color = color
        ..strokeWidth = 1;
      canvas.drawLine(Offset(x, highY), Offset(x, lowY), wickPaint);

      // 繪製實體
      final bodyPaint = Paint()
        ..color = color
        ..style = isGreen ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 1;

      final bodyTop = isGreen ? closeY : openY;
      final bodyBottom = isGreen ? openY : closeY;
      final bodyHeight = (bodyBottom - bodyTop).abs();

      canvas.drawRect(
        Rect.fromLTWH(
          x - bodyWidth / 2,
          bodyTop,
          bodyWidth,
          bodyHeight > 1 ? bodyHeight : 1,
        ),
        bodyPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return data != oldDelegate.data;
  }
}
