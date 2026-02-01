// lib/data/services/technical_analysis_service.dart
// 技術分析服務 - 計算各種技術指標

import 'dart:math';
import '../../domain/entities/stock.dart';
import '../../domain/entities/technical_indicators.dart';

class TechnicalAnalysisService {
  
  /// 計算所有技術指標
  TechnicalIndicators calculateAll(List<CandleData> data) {
    if (data.isEmpty) return TechnicalIndicators.empty();

    final closes = data.map((d) => d.close).toList();

    return TechnicalIndicators(
      ma5: calculateMA(closes, 5),
      ma10: calculateMA(closes, 10),
      ma20: calculateMA(closes, 20),
      ma60: calculateMA(closes, 60),
      rsi14: calculateRSI(closes, 14),
      macdLine: calculateMACD(closes)['macd']!,
      signalLine: calculateMACD(closes)['signal']!,
      histogram: calculateMACD(closes)['histogram']!,
      bollingerUpper: calculateBollinger(closes)['upper']!,
      bollingerMiddle: calculateBollinger(closes)['middle']!,
      bollingerLower: calculateBollinger(closes)['lower']!,
    );
  }

  /// 計算簡單移動平均線 (SMA)
  List<double> calculateMA(List<double> prices, int period) {
    if (prices.length < period) return [];

    final result = <double>[];
    
    for (int i = period - 1; i < prices.length; i++) {
      double sum = 0;
      for (int j = i - period + 1; j <= i; j++) {
        sum += prices[j];
      }
      result.add(sum / period);
    }

    return result;
  }

  /// 計算指數移動平均線 (EMA)
  List<double> calculateEMA(List<double> prices, int period) {
    if (prices.length < period) return [];

    final result = <double>[];
    final multiplier = 2 / (period + 1);

    // 第一個 EMA 值使用 SMA
    double sum = 0;
    for (int i = 0; i < period; i++) {
      sum += prices[i];
    }
    double ema = sum / period;
    result.add(ema);

    // 計算後續 EMA
    for (int i = period; i < prices.length; i++) {
      ema = (prices[i] - ema) * multiplier + ema;
      result.add(ema);
    }

    return result;
  }

  /// 計算 RSI (Relative Strength Index)
  /// period: 通常使用 14
  List<double> calculateRSI(List<double> prices, int period) {
    if (prices.length < period + 1) return [];

    final result = <double>[];
    final gains = <double>[];
    final losses = <double>[];

    // 計算價格變動
    for (int i = 1; i < prices.length; i++) {
      final change = prices[i] - prices[i - 1];
      gains.add(change > 0 ? change : 0);
      losses.add(change < 0 ? -change : 0);
    }

    // 計算初始平均漲幅和跌幅
    double avgGain = 0;
    double avgLoss = 0;
    for (int i = 0; i < period; i++) {
      avgGain += gains[i];
      avgLoss += losses[i];
    }
    avgGain /= period;
    avgLoss /= period;

    // 計算第一個 RSI
    if (avgLoss == 0) {
      result.add(100);
    } else {
      final rs = avgGain / avgLoss;
      result.add(100 - (100 / (1 + rs)));
    }

    // 使用 Wilder's Smoothing 計算後續 RSI
    for (int i = period; i < gains.length; i++) {
      avgGain = (avgGain * (period - 1) + gains[i]) / period;
      avgLoss = (avgLoss * (period - 1) + losses[i]) / period;

      if (avgLoss == 0) {
        result.add(100);
      } else {
        final rs = avgGain / avgLoss;
        result.add(100 - (100 / (1 + rs)));
      }
    }

    return result;
  }

  /// 計算 MACD (Moving Average Convergence Divergence)
  /// 標準參數: fast=12, slow=26, signal=9
  Map<String, List<double>> calculateMACD(
    List<double> prices, {
    int fastPeriod = 12,
    int slowPeriod = 26,
    int signalPeriod = 9,
  }) {
    if (prices.length < slowPeriod) {
      return {
        'macd': [],
        'signal': [],
        'histogram': [],
      };
    }

    // 計算快線和慢線 EMA
    final emaFast = calculateEMA(prices, fastPeriod);
    final emaSlow = calculateEMA(prices, slowPeriod);

    // 對齊長度（慢線比較短）
    final offset = emaFast.length - emaSlow.length;
    final macdLine = <double>[];
    
    for (int i = 0; i < emaSlow.length; i++) {
      macdLine.add(emaFast[i + offset] - emaSlow[i]);
    }

    // 計算信號線（MACD 的 EMA）
    final signalLine = calculateEMA(macdLine, signalPeriod);

    // 計算柱狀圖
    final signalOffset = macdLine.length - signalLine.length;
    final histogram = <double>[];
    
    for (int i = 0; i < signalLine.length; i++) {
      histogram.add(macdLine[i + signalOffset] - signalLine[i]);
    }

    return {
      'macd': macdLine.sublist(signalOffset),
      'signal': signalLine,
      'histogram': histogram,
    };
  }

  /// 計算布林通道 (Bollinger Bands)
  /// 標準參數: period=20, multiplier=2
  Map<String, List<double>> calculateBollinger(
    List<double> prices, {
    int period = 20,
    double multiplier = 2,
  }) {
    if (prices.length < period) {
      return {
        'upper': [],
        'middle': [],
        'lower': [],
      };
    }

    final middle = calculateMA(prices, period);
    final upper = <double>[];
    final lower = <double>[];

    for (int i = period - 1; i < prices.length; i++) {
      // 計算標準差
      final slice = prices.sublist(i - period + 1, i + 1);
      final mean = middle[i - period + 1];
      
      double sumSquares = 0;
      for (final price in slice) {
        sumSquares += pow(price - mean, 2);
      }
      final stdDev = sqrt(sumSquares / period);

      upper.add(mean + multiplier * stdDev);
      lower.add(mean - multiplier * stdDev);
    }

    return {
      'upper': upper,
      'middle': middle,
      'lower': lower,
    };
  }

  /// 計算 KD 指標 (Stochastic Oscillator)
  /// 標準參數: kPeriod=9, dPeriod=3
  Map<String, List<double>> calculateKD(
    List<CandleData> data, {
    int kPeriod = 9,
    int dPeriod = 3,
  }) {
    if (data.length < kPeriod) {
      return {'k': [], 'd': []};
    }

    final kValues = <double>[];

    for (int i = kPeriod - 1; i < data.length; i++) {
      double highestHigh = double.negativeInfinity;
      double lowestLow = double.infinity;

      for (int j = i - kPeriod + 1; j <= i; j++) {
        if (data[j].high > highestHigh) highestHigh = data[j].high;
        if (data[j].low < lowestLow) lowestLow = data[j].low;
      }

      final close = data[i].close;
      final range = highestHigh - lowestLow;
      
      if (range == 0) {
        kValues.add(50);
      } else {
        kValues.add(((close - lowestLow) / range) * 100);
      }
    }

    // D 值是 K 值的 SMA
    final dValues = calculateMA(kValues, dPeriod);

    return {
      'k': kValues.sublist(dPeriod - 1),
      'd': dValues,
    };
  }

  /// 計算威廉指標 (Williams %R)
  List<double> calculateWilliamsR(List<CandleData> data, {int period = 14}) {
    if (data.length < period) return [];

    final result = <double>[];

    for (int i = period - 1; i < data.length; i++) {
      double highestHigh = double.negativeInfinity;
      double lowestLow = double.infinity;

      for (int j = i - period + 1; j <= i; j++) {
        if (data[j].high > highestHigh) highestHigh = data[j].high;
        if (data[j].low < lowestLow) lowestLow = data[j].low;
      }

      final close = data[i].close;
      final range = highestHigh - lowestLow;

      if (range == 0) {
        result.add(-50);
      } else {
        result.add(((highestHigh - close) / range) * -100);
      }
    }

    return result;
  }

  /// 計算平均真實範圍 (ATR)
  List<double> calculateATR(List<CandleData> data, {int period = 14}) {
    if (data.length < period + 1) return [];

    final trValues = <double>[];

    // 計算 True Range
    for (int i = 1; i < data.length; i++) {
      final high = data[i].high;
      final low = data[i].low;
      final prevClose = data[i - 1].close;

      final tr = [
        high - low,
        (high - prevClose).abs(),
        (low - prevClose).abs(),
      ].reduce(max);

      trValues.add(tr);
    }

    // 計算 ATR（TR 的 EMA）
    return calculateEMA(trValues, period);
  }

  /// 判斷黃金交叉/死亡交叉
  /// 返回: 1 = 黃金交叉, -1 = 死亡交叉, 0 = 無交叉
  int detectCrossover(List<double> fast, List<double> slow) {
    if (fast.length < 2 || slow.length < 2) return 0;

    final fastLen = fast.length;
    final slowLen = slow.length;
    final minLen = min(fastLen, slowLen);

    final fastCurrent = fast[fastLen - 1];
    final fastPrev = fast[fastLen - 2];
    final slowCurrent = slow[slowLen - 1];
    final slowPrev = slow[slowLen - 2];

    // 黃金交叉：快線從下方穿越慢線
    if (fastPrev <= slowPrev && fastCurrent > slowCurrent) {
      return 1;
    }

    // 死亡交叉：快線從上方穿越慢線
    if (fastPrev >= slowPrev && fastCurrent < slowCurrent) {
      return -1;
    }

    return 0;
  }

  /// 分析整體技術面
  Map<String, dynamic> analyze(List<CandleData> data) {
    if (data.isEmpty) {
      return {
        'signal': '無資料',
        'strength': 0,
        'details': {},
      };
    }

    final indicators = calculateAll(data);
    int bullishScore = 0;
    int bearishScore = 0;
    final details = <String, String>{};

    // RSI 分析
    if (indicators.rsi14.isNotEmpty) {
      final rsi = indicators.rsi14.last;
      details['RSI'] = indicators.rsiSignal;
      if (rsi <= 30) bullishScore += 2;
      else if (rsi <= 40) bullishScore += 1;
      else if (rsi >= 70) bearishScore += 2;
      else if (rsi >= 60) bearishScore += 1;
    }

    // MACD 分析
    details['MACD'] = indicators.macdSignal;
    if (indicators.latestMacd != null && indicators.latestSignal != null) {
      if (indicators.latestMacd! > indicators.latestSignal!) {
        bullishScore += indicators.latestMacd! > 0 ? 2 : 1;
      } else {
        bearishScore += indicators.latestMacd! < 0 ? 2 : 1;
      }
    }

    // 均線分析
    details['均線'] = indicators.maArrangement;
    switch (indicators.maArrangement) {
      case '多頭排列':
        bullishScore += 2;
        break;
      case '空頭排列':
        bearishScore += 2;
        break;
    }

    // 總結
    final totalScore = bullishScore - bearishScore;
    String signal;
    if (totalScore >= 3) {
      signal = '強烈買入';
    } else if (totalScore >= 1) {
      signal = '買入';
    } else if (totalScore <= -3) {
      signal = '強烈賣出';
    } else if (totalScore <= -1) {
      signal = '賣出';
    } else {
      signal = '中性';
    }

    return {
      'signal': signal,
      'strength': totalScore,
      'bullishScore': bullishScore,
      'bearishScore': bearishScore,
      'details': details,
      'suggestion': indicators.overallSuggestion,
    };
  }
}
