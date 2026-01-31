// lib/domain/entities/advice.dart
// 投資建議實體定義

enum AdviceAction { buy, sell, hold }

enum RiskLevel { low, medium, high }

enum ReasonType { technical, fundamental, sentiment, news }

enum ReasonImpact { positive, negative, neutral }

class InvestmentAdvice {
  final String id;
  final String symbol;
  final String stockName;
  final AdviceAction action;
  final int confidence; // 0-100
  final double? targetPrice;
  final double? stopLoss;
  final double currentPrice;
  final List<AdviceReason> reasons;
  final RiskLevel riskLevel;
  final List<String> suitableFor; // conservative, moderate, aggressive
  final DateTime generatedAt;
  final DateTime validUntil;

  const InvestmentAdvice({
    required this.id,
    required this.symbol,
    required this.stockName,
    required this.action,
    required this.confidence,
    this.targetPrice,
    this.stopLoss,
    required this.currentPrice,
    required this.reasons,
    required this.riskLevel,
    required this.suitableFor,
    required this.generatedAt,
    required this.validUntil,
  });

  String get actionText {
    switch (action) {
      case AdviceAction.buy:
        return '買入';
      case AdviceAction.sell:
        return '賣出';
      case AdviceAction.hold:
        return '持有';
    }
  }

  String get riskLevelText {
    switch (riskLevel) {
      case RiskLevel.low:
        return '低風險';
      case RiskLevel.medium:
        return '中風險';
      case RiskLevel.high:
        return '高風險';
    }
  }

  double? get potentialGainPercent {
    if (targetPrice == null) return null;
    return ((targetPrice! - currentPrice) / currentPrice) * 100;
  }

  double? get potentialLossPercent {
    if (stopLoss == null) return null;
    return ((stopLoss! - currentPrice) / currentPrice) * 100;
  }

  bool get isExpired => DateTime.now().isAfter(validUntil);
}

class AdviceReason {
  final ReasonType type;
  final String description;
  final ReasonImpact impact;

  const AdviceReason({
    required this.type,
    required this.description,
    required this.impact,
  });

  String get typeText {
    switch (type) {
      case ReasonType.technical:
        return '技術面';
      case ReasonType.fundamental:
        return '基本面';
      case ReasonType.sentiment:
        return '情緒面';
      case ReasonType.news:
        return '新聞';
    }
  }

  String get typeIcon {
    switch (type) {
      case ReasonType.technical:
        return '📊';
      case ReasonType.fundamental:
        return '📈';
      case ReasonType.sentiment:
        return '💭';
      case ReasonType.news:
        return '📰';
    }
  }
}

// 技術分析數據
class TechnicalAnalysis {
  final double score;
  final TechnicalIndicators indicators;
  final List<double> supportLevels;
  final List<double> resistanceLevels;
  final String signal; // bullish, bearish, neutral

  const TechnicalAnalysis({
    required this.score,
    required this.indicators,
    required this.supportLevels,
    required this.resistanceLevels,
    required this.signal,
  });
}

class TechnicalIndicators {
  final IndicatorValue rsi;
  final IndicatorValue macd;
  final MovingAverages movingAverages;
  final BollingerBands bollingerBands;

  const TechnicalIndicators({
    required this.rsi,
    required this.macd,
    required this.movingAverages,
    required this.bollingerBands,
  });
}

class IndicatorValue {
  final double value;
  final String signal;

  const IndicatorValue({
    required this.value,
    required this.signal,
  });
}

class MovingAverages {
  final double ma20;
  final double ma50;
  final double ma200;
  final String signal;

  const MovingAverages({
    required this.ma20,
    required this.ma50,
    required this.ma200,
    required this.signal,
  });
}

class BollingerBands {
  final double upper;
  final double middle;
  final double lower;

  const BollingerBands({
    required this.upper,
    required this.middle,
    required this.lower,
  });
}

// 基本面分析
class FundamentalAnalysis {
  final double score;
  final FundamentalMetrics metrics;
  final String comparedToIndustry; // above, average, below

  const FundamentalAnalysis({
    required this.score,
    required this.metrics,
    required this.comparedToIndustry,
  });
}

class FundamentalMetrics {
  final double pe;
  final double pb;
  final double eps;
  final double epsGrowth;
  final double roe;
  final double debtToEquity;
  final double? dividendYield;

  const FundamentalMetrics({
    required this.pe,
    required this.pb,
    required this.eps,
    required this.epsGrowth,
    required this.roe,
    required this.debtToEquity,
    this.dividendYield,
  });
}

// 情緒分析
class SentimentAnalysis {
  final double score;
  final int newsCount;
  final int positiveNews;
  final int negativeNews;
  final List<NewsItem> recentNews;

  const SentimentAnalysis({
    required this.score,
    required this.newsCount,
    required this.positiveNews,
    required this.negativeNews,
    required this.recentNews,
  });

  double get positiveRatio => newsCount > 0 ? positiveNews / newsCount : 0;
}

class NewsItem {
  final String title;
  final String source;
  final String url;
  final String sentiment; // positive, negative, neutral
  final DateTime publishedAt;

  const NewsItem({
    required this.title,
    required this.source,
    required this.url,
    required this.sentiment,
    required this.publishedAt,
  });
}
