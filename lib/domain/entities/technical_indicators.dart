// lib/domain/entities/technical_indicators.dart
// 技術指標實體

class TechnicalIndicators {
  // 移動平均線
  final List<double> ma5;
  final List<double> ma10;
  final List<double> ma20;
  final List<double> ma60;

  // RSI
  final List<double> rsi14;

  // MACD
  final List<double> macdLine;     // DIF
  final List<double> signalLine;   // DEA
  final List<double> histogram;    // MACD 柱狀圖

  // 布林通道
  final List<double> bollingerUpper;
  final List<double> bollingerMiddle;
  final List<double> bollingerLower;

  const TechnicalIndicators({
    required this.ma5,
    required this.ma10,
    required this.ma20,
    required this.ma60,
    required this.rsi14,
    required this.macdLine,
    required this.signalLine,
    required this.histogram,
    required this.bollingerUpper,
    required this.bollingerMiddle,
    required this.bollingerLower,
  });

  // 空的指標
  factory TechnicalIndicators.empty() {
    return const TechnicalIndicators(
      ma5: [],
      ma10: [],
      ma20: [],
      ma60: [],
      rsi14: [],
      macdLine: [],
      signalLine: [],
      histogram: [],
      bollingerUpper: [],
      bollingerMiddle: [],
      bollingerLower: [],
    );
  }

  // 取得最新 RSI
  double? get latestRsi => rsi14.isNotEmpty ? rsi14.last : null;

  // 取得最新 MACD
  double? get latestMacd => macdLine.isNotEmpty ? macdLine.last : null;

  // 取得最新信號線
  double? get latestSignal => signalLine.isNotEmpty ? signalLine.last : null;

  // 取得最新柱狀圖值
  double? get latestHistogram => histogram.isNotEmpty ? histogram.last : null;

  // RSI 訊號判斷
  String get rsiSignal {
    final rsi = latestRsi;
    if (rsi == null) return '無資料';
    if (rsi >= 80) return '極度超買';
    if (rsi >= 70) return '超買';
    if (rsi <= 20) return '極度超賣';
    if (rsi <= 30) return '超賣';
    if (rsi >= 50) return '偏多';
    return '偏空';
  }

  // MACD 訊號判斷
  String get macdSignal {
    final macd = latestMacd;
    final signal = latestSignal;
    if (macd == null || signal == null) return '無資料';
    
    if (macd > signal && macd > 0) return '強勢多頭';
    if (macd > signal) return '多頭';
    if (macd < signal && macd < 0) return '強勢空頭';
    return '空頭';
  }

  // 均線排列判斷
  String get maArrangement {
    if (ma5.isEmpty || ma10.isEmpty || ma20.isEmpty) return '無資料';
    
    final m5 = ma5.last;
    final m10 = ma10.last;
    final m20 = ma20.last;
    
    if (m5 > m10 && m10 > m20) return '多頭排列';
    if (m5 < m10 && m10 < m20) return '空頭排列';
    return '整理格局';
  }

  // 綜合建議
  String get overallSuggestion {
    int bullishCount = 0;
    int bearishCount = 0;

    // RSI
    final rsi = latestRsi;
    if (rsi != null) {
      if (rsi <= 30) bullishCount++;
      if (rsi >= 70) bearishCount++;
    }

    // MACD
    final macd = latestMacd;
    final signal = latestSignal;
    if (macd != null && signal != null) {
      if (macd > signal) bullishCount++;
      else bearishCount++;
    }

    // 均線
    final arrangement = maArrangement;
    if (arrangement == '多頭排列') bullishCount++;
    if (arrangement == '空頭排列') bearishCount++;

    if (bullishCount >= 2) return '偏多操作';
    if (bearishCount >= 2) return '偏空操作';
    return '觀望為主';
  }
}

/// 單一指標數據點
class IndicatorPoint {
  final DateTime date;
  final double value;

  const IndicatorPoint({
    required this.date,
    required this.value,
  });
}

/// MACD 數據點
class MACDPoint {
  final DateTime date;
  final double dif;    // MACD 線
  final double dea;    // 信號線
  final double bar;    // 柱狀圖

  const MACDPoint({
    required this.date,
    required this.dif,
    required this.dea,
    required this.bar,
  });

  bool get isPositive => bar >= 0;
}

/// 布林通道數據點
class BollingerPoint {
  final DateTime date;
  final double upper;
  final double middle;
  final double lower;

  const BollingerPoint({
    required this.date,
    required this.upper,
    required this.middle,
    required this.lower,
  });

  // 帶寬
  double get bandwidth => upper - lower;
  
  // 帶寬百分比
  double get bandwidthPercent => (bandwidth / middle) * 100;
}
