// lib/domain/entities/stock.dart
// 股票實體定義

class Stock {
  final String symbol;
  final String name;
  final String exchange;
  final double price;
  final double change;
  final double changePercent;
  final double open;
  final double high;
  final double low;
  final int volume;
  final double? marketCap;
  final double? peRatio;
  final double? dividendYield;
  final DateTime updatedAt;

  const Stock({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.open,
    required this.high,
    required this.low,
    required this.volume,
    this.marketCap,
    this.peRatio,
    this.dividendYield,
    required this.updatedAt,
  });

  bool get isPositive => change >= 0;
  
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  
  String get formattedChange {
    final sign = isPositive ? '+' : '';
    return '$sign${change.toStringAsFixed(2)}';
  }
  
  String get formattedChangePercent {
    final sign = isPositive ? '+' : '';
    return '$sign${changePercent.toStringAsFixed(2)}%';
  }

  Stock copyWith({
    String? symbol,
    String? name,
    String? exchange,
    double? price,
    double? change,
    double? changePercent,
    double? open,
    double? high,
    double? low,
    int? volume,
    double? marketCap,
    double? peRatio,
    double? dividendYield,
    DateTime? updatedAt,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      exchange: exchange ?? this.exchange,
      price: price ?? this.price,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      open: open ?? this.open,
      high: high ?? this.high,
      low: low ?? this.low,
      volume: volume ?? this.volume,
      marketCap: marketCap ?? this.marketCap,
      peRatio: peRatio ?? this.peRatio,
      dividendYield: dividendYield ?? this.dividendYield,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Stock && other.symbol == symbol;
  }

  @override
  int get hashCode => symbol.hashCode;
}

// 股票搜尋結果
class StockSearchResult {
  final String symbol;
  final String name;
  final String exchange;
  final String type; // stock, etf, index

  const StockSearchResult({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.type,
  });
}

// K線數據
class CandleData {
  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;
  final int volume;

  const CandleData({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  bool get isGreen => close >= open;
}

// 市場指數
class MarketIndex {
  final String symbol;
  final String name;
  final double value;
  final double change;
  final double changePercent;

  const MarketIndex({
    required this.symbol,
    required this.name,
    required this.value,
    required this.change,
    required this.changePercent,
  });

  bool get isPositive => change >= 0;
}
