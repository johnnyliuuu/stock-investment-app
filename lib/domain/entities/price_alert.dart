// lib/domain/entities/price_alert.dart
// 價格警報實體

class PriceAlert {
  final String id;
  final String symbol;
  final String stockName;
  final AlertType type;
  final double targetPrice;
  final double? currentPrice;
  final bool isEnabled;
  final bool isTriggered;
  final DateTime createdAt;
  final DateTime? triggeredAt;

  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.stockName,
    required this.type,
    required this.targetPrice,
    this.currentPrice,
    this.isEnabled = true,
    this.isTriggered = false,
    required this.createdAt,
    this.triggeredAt,
  });

  // 從 Firestore 文件建立
  factory PriceAlert.fromFirestore(Map<String, dynamic> data, String id) {
    return PriceAlert(
      id: id,
      symbol: data['symbol'] ?? '',
      stockName: data['stockName'] ?? '',
      type: AlertType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => AlertType.above,
      ),
      targetPrice: (data['targetPrice'] ?? 0).toDouble(),
      currentPrice: data['currentPrice']?.toDouble(),
      isEnabled: data['isEnabled'] ?? true,
      isTriggered: data['isTriggered'] ?? false,
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      triggeredAt: data['triggeredAt']?.toDate(),
    );
  }

  // 轉換為 Firestore 文件
  Map<String, dynamic> toFirestore() {
    return {
      'symbol': symbol,
      'stockName': stockName,
      'type': type.name,
      'targetPrice': targetPrice,
      'currentPrice': currentPrice,
      'isEnabled': isEnabled,
      'isTriggered': isTriggered,
      'createdAt': createdAt,
      'triggeredAt': triggeredAt,
    };
  }

  // 複製並修改
  PriceAlert copyWith({
    String? id,
    String? symbol,
    String? stockName,
    AlertType? type,
    double? targetPrice,
    double? currentPrice,
    bool? isEnabled,
    bool? isTriggered,
    DateTime? createdAt,
    DateTime? triggeredAt,
  }) {
    return PriceAlert(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      stockName: stockName ?? this.stockName,
      type: type ?? this.type,
      targetPrice: targetPrice ?? this.targetPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      isEnabled: isEnabled ?? this.isEnabled,
      isTriggered: isTriggered ?? this.isTriggered,
      createdAt: createdAt ?? this.createdAt,
      triggeredAt: triggeredAt ?? this.triggeredAt,
    );
  }

  // 取得條件描述
  String get conditionText {
    switch (type) {
      case AlertType.above:
        return '高於 ${targetPrice.toStringAsFixed(2)}';
      case AlertType.below:
        return '低於 ${targetPrice.toStringAsFixed(2)}';
      case AlertType.percentUp:
        return '漲幅達 ${targetPrice.toStringAsFixed(1)}%';
      case AlertType.percentDown:
        return '跌幅達 ${targetPrice.toStringAsFixed(1)}%';
    }
  }

  // 取得類型圖示
  String get typeIcon {
    switch (type) {
      case AlertType.above:
        return '📈';
      case AlertType.below:
        return '📉';
      case AlertType.percentUp:
        return '🔺';
      case AlertType.percentDown:
        return '🔻';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PriceAlert && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// 警報類型
enum AlertType {
  above,      // 價格高於
  below,      // 價格低於
  percentUp,  // 漲幅百分比
  percentDown, // 跌幅百分比
}

/// AlertType 擴展
extension AlertTypeExtension on AlertType {
  String get displayName {
    switch (this) {
      case AlertType.above:
        return '價格高於';
      case AlertType.below:
        return '價格低於';
      case AlertType.percentUp:
        return '漲幅達到';
      case AlertType.percentDown:
        return '跌幅達到';
    }
  }

  String get unit {
    switch (this) {
      case AlertType.above:
      case AlertType.below:
        return '元';
      case AlertType.percentUp:
      case AlertType.percentDown:
        return '%';
    }
  }
}
