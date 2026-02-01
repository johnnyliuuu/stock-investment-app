// lib/presentation/widgets/indicator_chart.dart
// 技術指標圖表元件

import 'package:flutter/material.dart';
import '../../domain/entities/stock.dart';

enum IndicatorType {
  rsi,
  macd,
  bollinger,
  ma,
}

class IndicatorChart extends StatelessWidget {
  final List<double> data;
  final List<double>? data2;
  final List<double>? data3;
  final List<CandleData> chartData;
  final IndicatorType type;
  final List<double>? prices; // 用於布林通道顯示價格線

  const IndicatorChart({
    super.key,
    required this.data,
    this.data2,
    this.data3,
    required this.chartData,
    required this.type,
    this.prices,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(
        child: Text('數據不足', style: TextStyle(color: Colors.grey)),
      );
    }

    return CustomPaint(
      painter: _IndicatorPainter(
        data: data,
        data2: data2,
        data3: data3,
        type: type,
        prices: prices,
      ),
      size: Size.infinite,
    );
  }
}

class _IndicatorPainter extends CustomPainter {
  final List<double> data;
  final List<double>? data2;
  final List<double>? data3;
  final IndicatorType type;
  final List<double>? prices;

  _IndicatorPainter({
    required this.data,
    this.data2,
    this.data3,
    required this.type,
    this.prices,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    switch (type) {
      case IndicatorType.rsi:
        _paintRSI(canvas, size);
        break;
      case IndicatorType.macd:
        _paintMACD(canvas, size);
        break;
      case IndicatorType.bollinger:
        _paintBollinger(canvas, size);
        break;
      case IndicatorType.ma:
        _paintMA(canvas, size);
        break;
    }
  }

  void _paintRSI(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final padding = 10.0;
    final chartWidth = width - padding * 2;
    final chartHeight = height - padding * 2;

    // 背景區域
    // 超買區 (70-100)
    final overboughtPaint = Paint()
      ..color = Colors.red.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        padding,
        padding,
        chartWidth,
        chartHeight * 0.3,
      ),
      overboughtPaint,
    );

    // 超賣區 (0-30)
    final oversoldPaint = Paint()
      ..color = Colors.green.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        padding,
        padding + chartHeight * 0.7,
        chartWidth,
        chartHeight * 0.3,
      ),
      oversoldPaint,
    );

    // 參考線
    final linePaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // 70 線
    final y70 = padding + chartHeight * 0.3;
    canvas.drawLine(Offset(padding, y70), Offset(width - padding, y70), linePaint);

    // 50 線
    final y50 = padding + chartHeight * 0.5;
    canvas.drawLine(Offset(padding, y50), Offset(width - padding, y50), linePaint);

    // 30 線
    final y30 = padding + chartHeight * 0.7;
    canvas.drawLine(Offset(padding, y30), Offset(width - padding, y30), linePaint);

    // RSI 線
    final rsiPaint = Paint()
      ..color = Colors.purple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    final stepX = chartWidth / (data.length - 1).clamp(1, double.infinity);

    for (int i = 0; i < data.length; i++) {
      final x = padding + i * stepX;
      final y = padding + chartHeight * (1 - data[i] / 100);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, rsiPaint);

    // 最新值標籤
    if (data.isNotEmpty) {
      final lastValue = data.last;
      final textPainter = TextPainter(
        text: TextSpan(
          text: lastValue.toStringAsFixed(1),
          style: TextStyle(
            color: lastValue >= 70 ? Colors.red : (lastValue <= 30 ? Colors.green : Colors.purple),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(width - padding - textPainter.width, padding + chartHeight * (1 - lastValue / 100) - 8),
      );
    }
  }

  void _paintMACD(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final padding = 10.0;
    final chartWidth = width - padding * 2;
    final chartHeight = height - padding * 2;

    // 計算範圍
    final allValues = [...data];
    if (data2 != null) allValues.addAll(data2!);
    if (data3 != null) allValues.addAll(data3!);
    
    final maxValue = allValues.reduce((a, b) => a > b ? a : b);
    final minValue = allValues.reduce((a, b) => a < b ? a : b);
    final range = (maxValue - minValue).abs();
    final rangeWithPadding = range * 1.2;
    final midValue = (maxValue + minValue) / 2;

    // 零線
    final zeroY = padding + chartHeight * (1 - (0 - midValue + rangeWithPadding / 2) / rangeWithPadding);
    final zeroLinePaint = Paint()
      ..color = Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(Offset(padding, zeroY), Offset(width - padding, zeroY), zeroLinePaint);

    // 柱狀圖
    if (data3 != null && data3!.isNotEmpty) {
      final barWidth = chartWidth / data3!.length * 0.6;
      final stepX = chartWidth / data3!.length;

      for (int i = 0; i < data3!.length; i++) {
        final value = data3![i];
        final x = padding + i * stepX + (stepX - barWidth) / 2;
        final y = padding + chartHeight * (1 - (value - midValue + rangeWithPadding / 2) / rangeWithPadding);

        final barPaint = Paint()
          ..color = value >= 0 ? Colors.red.withOpacity(0.6) : Colors.green.withOpacity(0.6)
          ..style = PaintingStyle.fill;

        canvas.drawRect(
          Rect.fromPoints(Offset(x, zeroY), Offset(x + barWidth, y)),
          barPaint,
        );
      }
    }

    // MACD 線 (DIF)
    _drawLine(canvas, size, data, Colors.blue, midValue, rangeWithPadding, padding);

    // 信號線 (DEA)
    if (data2 != null && data2!.isNotEmpty) {
      _drawLine(canvas, size, data2!, Colors.orange, midValue, rangeWithPadding, padding);
    }
  }

  void _paintBollinger(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final padding = 10.0;
    final chartWidth = width - padding * 2;
    final chartHeight = height - padding * 2;

    // 計算範圍
    final allValues = [...data];
    if (data2 != null) allValues.addAll(data2!);
    if (data3 != null) allValues.addAll(data3!);
    if (prices != null) allValues.addAll(prices!);

    final maxValue = allValues.reduce((a, b) => a > b ? a : b);
    final minValue = allValues.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;
    final rangeWithPadding = range * 1.1;
    final adjustedMin = minValue - range * 0.05;

    double toY(double value) {
      return padding + chartHeight * (1 - (value - adjustedMin) / rangeWithPadding);
    }

    // 填充上下軌之間區域
    if (data.isNotEmpty && data3 != null && data3!.isNotEmpty) {
      final fillPaint = Paint()
        ..color = Colors.blue.withOpacity(0.1)
        ..style = PaintingStyle.fill;

      final fillPath = Path();
      final stepX = chartWidth / (data.length - 1).clamp(1, double.infinity);

      // 上軌
      for (int i = 0; i < data.length; i++) {
        final x = padding + i * stepX;
        final y = toY(data[i]);
        if (i == 0) {
          fillPath.moveTo(x, y);
        } else {
          fillPath.lineTo(x, y);
        }
      }

      // 下軌（反向）
      for (int i = data3!.length - 1; i >= 0; i--) {
        final x = padding + i * stepX;
        final y = toY(data3![i]);
        fillPath.lineTo(x, y);
      }

      fillPath.close();
      canvas.drawPath(fillPath, fillPaint);
    }

    // 上軌
    _drawLineWithRange(canvas, size, data, Colors.blue, adjustedMin, rangeWithPadding, padding);

    // 中軌
    if (data2 != null && data2!.isNotEmpty) {
      _drawLineWithRange(canvas, size, data2!, Colors.orange, adjustedMin, rangeWithPadding, padding);
    }

    // 下軌
    if (data3 != null && data3!.isNotEmpty) {
      _drawLineWithRange(canvas, size, data3!, Colors.blue, adjustedMin, rangeWithPadding, padding);
    }

    // 價格線
    if (prices != null && prices!.isNotEmpty) {
      _drawLineWithRange(canvas, size, prices!, Colors.black, adjustedMin, rangeWithPadding, padding, strokeWidth: 1.5);
    }
  }

  void _paintMA(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    // 計算範圍
    final allValues = [...data];
    if (data2 != null) allValues.addAll(data2!);
    if (data3 != null) allValues.addAll(data3!);

    final maxValue = allValues.reduce((a, b) => a > b ? a : b);
    final minValue = allValues.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;
    final rangeWithPadding = range * 1.1;
    final adjustedMin = minValue - range * 0.05;

    final padding = 10.0;

    _drawLineWithRange(canvas, size, data, Colors.blue, adjustedMin, rangeWithPadding, padding);
    
    if (data2 != null && data2!.isNotEmpty) {
      _drawLineWithRange(canvas, size, data2!, Colors.orange, adjustedMin, rangeWithPadding, padding);
    }
    
    if (data3 != null && data3!.isNotEmpty) {
      _drawLineWithRange(canvas, size, data3!, Colors.purple, adjustedMin, rangeWithPadding, padding);
    }
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> values,
    Color color,
    double midValue,
    double range,
    double padding,
  ) {
    if (values.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final chartWidth = width - padding * 2;
    final chartHeight = height - padding * 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    final stepX = chartWidth / (values.length - 1).clamp(1, double.infinity);

    for (int i = 0; i < values.length; i++) {
      final x = padding + i * stepX;
      final y = padding + chartHeight * (1 - (values[i] - midValue + range / 2) / range);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  void _drawLineWithRange(
    Canvas canvas,
    Size size,
    List<double> values,
    Color color,
    double minValue,
    double range,
    double padding, {
    double strokeWidth = 2,
  }) {
    if (values.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final chartWidth = width - padding * 2;
    final chartHeight = height - padding * 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path();
    final stepX = chartWidth / (values.length - 1).clamp(1, double.infinity);

    for (int i = 0; i < values.length; i++) {
      final x = padding + i * stepX;
      final y = padding + chartHeight * (1 - (values[i] - minValue) / range);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
