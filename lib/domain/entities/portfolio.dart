// lib/domain/entities/portfolio.dart
// 投資組合實體定義

class Portfolio {
  final List<Holding> holdings;
  final PortfolioSummary summary;
  final DateTime lastUpdated;

  const Portfolio({
    required this.holdings,
    required this.summary,
    required this.lastUpdated,
  });

  static Portfolio empty() => Portfolio(
    holdings: const [],
    summary: PortfolioSummary.empty(),
    lastUpdated: DateTime.now(),
  );
}

class Holding {
  final String id;
  final String symbol;
  final String name;
  final int shares;
  final double avgCost;
  final DateTime purchaseDate;
  final String? notes;
  
  // 計算屬性（需要即時價格）
  final double? currentPrice;
  
  const Holding({
    required this.id,
    required this.symbol,
    required this.name,
    required this.shares,
    required this.avgCost,
    required this.purchaseDate,
    this.notes,
    this.currentPrice,
  });

  double get totalCost => shares * avgCost;
  
  double? get marketValue => currentPrice != null ? shares * currentPrice! : null;
  
  double? get gain => marketValue != null ? marketValue! - totalCost : null;
  
  double? get gainPercent => gain != null ? (gain! / totalCost) * 100 : null;

  String get formattedGain {
    if (gain == null) return '--';
    final sign = gain! >= 0 ? '+' : '';
    return '$sign\$${gain!.toStringAsFixed(2)}';
  }

  String get formattedGainPercent {
    if (gainPercent == null) return '--';
    final sign = gainPercent! >= 0 ? '+' : '';
    return '$sign${gainPercent!.toStringAsFixed(2)}%';
  }

  Holding copyWith({
    String? id,
    String? symbol,
    String? name,
    int? shares,
    double? avgCost,
    DateTime? purchaseDate,
    String? notes,
    double? currentPrice,
  }) {
    return Holding(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      shares: shares ?? this.shares,
      avgCost: avgCost ?? this.avgCost,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      currentPrice: currentPrice ?? this.currentPrice,
    );
  }
}

class PortfolioSummary {
  final double totalValue;
  final double totalCost;
  final double totalGain;
  final double totalGainPercent;
  final double dayChange;
  final double dayChangePercent;
  final int holdingCount;

  const PortfolioSummary({
    required this.totalValue,
    required this.totalCost,
    required this.totalGain,
    required this.totalGainPercent,
    required this.dayChange,
    required this.dayChangePercent,
    required this.holdingCount,
  });

  static PortfolioSummary empty() => const PortfolioSummary(
    totalValue: 0,
    totalCost: 0,
    totalGain: 0,
    totalGainPercent: 0,
    dayChange: 0,
    dayChangePercent: 0,
    holdingCount: 0,
  );

  bool get isPositive => totalGain >= 0;
  bool get isDayPositive => dayChange >= 0;

  String get formattedTotalValue => '\$${totalValue.toStringAsFixed(2)}';
  
  String get formattedTotalGain {
    final sign = isPositive ? '+' : '';
    return '$sign\$${totalGain.toStringAsFixed(2)}';
  }
  
  String get formattedTotalGainPercent {
    final sign = isPositive ? '+' : '';
    return '$sign${totalGainPercent.toStringAsFixed(2)}%';
  }
  
  String get formattedDayChange {
    final sign = isDayPositive ? '+' : '';
    return '$sign\$${dayChange.toStringAsFixed(2)}';
  }
  
  String get formattedDayChangePercent {
    final sign = isDayPositive ? '+' : '';
    return '$sign${dayChangePercent.toStringAsFixed(2)}%';
  }
}

// 資產配置
class PortfolioAllocation {
  final List<AllocationItem> bySector;
  final List<AllocationItem> byRegion;
  final List<AllocationItem> byType;

  const PortfolioAllocation({
    required this.bySector,
    required this.byRegion,
    required this.byType,
  });
}

class AllocationItem {
  final String name;
  final double value;
  final double percentage;

  const AllocationItem({
    required this.name,
    required this.value,
    required this.percentage,
  });
}

// 風險分析
class PortfolioRiskAnalysis {
  final String overallRisk; // low, medium, high
  final double beta;
  final double volatility;
  final double? sharpeRatio;
  final int diversificationScore; // 0-100
  final List<String> recommendations;

  const PortfolioRiskAnalysis({
    required this.overallRisk,
    required this.beta,
    required this.volatility,
    this.sharpeRatio,
    required this.diversificationScore,
    required this.recommendations,
  });

  String get overallRiskText {
    switch (overallRisk) {
      case 'low':
        return '低風險';
      case 'medium':
        return '中風險';
      case 'high':
        return '高風險';
      default:
        return overallRisk;
    }
  }
}

// 交易記錄
enum TransactionType { buy, sell }

class Transaction {
  final String id;
  final String symbol;
  final String stockName;
  final TransactionType type;
  final int shares;
  final double price;
  final double? fees;
  final DateTime date;
  final String? notes;

  const Transaction({
    required this.id,
    required this.symbol,
    required this.stockName,
    required this.type,
    required this.shares,
    required this.price,
    this.fees,
    required this.date,
    this.notes,
  });

  double get total => shares * price + (fees ?? 0);

  String get typeText => type == TransactionType.buy ? '買入' : '賣出';

  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
}
