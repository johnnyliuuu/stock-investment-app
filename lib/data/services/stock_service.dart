import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../domain/entities/stock.dart';
import '../../domain/entities/advice.dart';
import 'twse_service.dart';
import 'auth_service.dart';

enum MarketType { us, tw }

class StockService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TwseService _twseService = TwseService();
  final AuthService _authService = AuthService();

  // 取得用戶自選股集合路徑
  CollectionReference<Map<String, dynamic>> get _watchlistCollection {
    final uid = _authService.uid;
    if (uid == null) {
      throw Exception('用戶未登入');
    }
    return _firestore.collection('users').doc(uid).collection('watchlist');
  }
  
  // Alpha Vantage API Key (免費版)
  // 請到 https://www.alphavantage.co/support/#api-key 申請
  static const String _apiKey = 'YOUR_API_KEY';
  static const String _baseUrl = 'https://www.alphavantage.co/query';
  
  // 判斷股票市場類型
  MarketType getMarketType(String symbol) {
    // 台股代碼通常是 4-6 位數字
    if (RegExp(r'^\d{4,6}$').hasMatch(symbol)) {
      return MarketType.tw;
    }
    return MarketType.us;
  }

  // 取得自選股清單
  Future<List<Stock>> getWatchlist() async {
    try {
      final snapshot = await _watchlistCollection
          .orderBy('addedAt', descending: true)
          .get();

      final symbols = snapshot.docs.map((doc) => doc.id).toList();
      
      if (symbols.isEmpty) {
        return [];
      }

      // 分類台股和美股
      final twSymbols = symbols.where((s) => getMarketType(s) == MarketType.tw).toList();
      final usSymbols = symbols.where((s) => getMarketType(s) == MarketType.us).toList();

      // 批次取得台股（更有效率）
      final twStocks = twSymbols.isNotEmpty 
          ? await _twseService.getMultipleQuotes(twSymbols) 
          : <Stock>[];

      // 取得美股
      final usStocks = <Stock>[];
      for (final symbol in usSymbols) {
        final stock = await _getUsStock(symbol);
        if (stock != null) {
          usStocks.add(stock);
        }
      }

      return [...twStocks, ...usStocks];
    } catch (e) {
      print('Error getting watchlist: $e');
      // 回傳模擬資料
      return _getMockWatchlist();
    }
  }

  // 取得單一股票資訊
  Future<Stock?> getStock(String symbol) async {
    if (getMarketType(symbol) == MarketType.tw) {
      return _getTwStock(symbol);
    }
    return _getUsStock(symbol);
  }

  // 取得台股資訊
  Future<Stock?> _getTwStock(String symbol) async {
    final stock = await _twseService.getRealtimeQuote(symbol);
    return stock ?? _getMockTwStock(symbol);
  }

  // 取得美股資訊
  Future<Stock?> _getUsStock(String symbol) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?function=GLOBAL_QUOTE&symbol=$symbol&apikey=$_apiKey'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final quote = data['Global Quote'];
        
        if (quote != null && quote.isNotEmpty) {
          return Stock(
            symbol: quote['01. symbol'] ?? symbol,
            name: symbol, // Alpha Vantage 不提供名稱，需要另外查詢
            exchange: 'NYSE',
            price: double.tryParse(quote['05. price'] ?? '0') ?? 0,
            change: double.tryParse(quote['09. change'] ?? '0') ?? 0,
            changePercent: double.tryParse(
              (quote['10. change percent'] ?? '0%').replaceAll('%', ''),
            ) ?? 0,
            open: double.tryParse(quote['02. open'] ?? '0') ?? 0,
            high: double.tryParse(quote['03. high'] ?? '0') ?? 0,
            low: double.tryParse(quote['04. low'] ?? '0') ?? 0,
            volume: int.tryParse(quote['06. volume'] ?? '0') ?? 0,
            updatedAt: DateTime.now(),
          );
        }
      }
      
      // API 失敗時回傳模擬資料
      return _getMockStock(symbol);
    } catch (e) {
      print('Error fetching stock $symbol: $e');
      return _getMockStock(symbol);
    }
  }

  // 取得市場指數（包含即時台股加權指數）
  Future<List<MarketIndex>> getMarketIndices() async {
    final indices = <MarketIndex>[];
    
    // 嘗試取得即時台股加權指數
    try {
      final taiex = await _twseService.getTaiexIndex();
      if (taiex != null) {
        indices.add(taiex);
      }
    } catch (e) {
      print('Error fetching TAIEX: $e');
    }
    
    // 美股指數使用模擬資料（免費 API 通常不提供）
    indices.addAll([
      const MarketIndex(
        symbol: 'SPX',
        name: 'S&P 500',
        value: 5234.56,
        change: 23.45,
        changePercent: 0.45,
      ),
      const MarketIndex(
        symbol: 'DJI',
        name: '道瓊工業',
        value: 39876.54,
        change: -45.23,
        changePercent: -0.11,
      ),
      const MarketIndex(
        symbol: 'IXIC',
        name: 'NASDAQ',
        value: 16789.12,
        change: 56.78,
        changePercent: 0.34,
      ),
    ]);
    
    // 如果沒有取得即時台股指數，加入模擬資料
    if (!indices.any((i) => i.symbol == 'TWII')) {
      indices.add(const MarketIndex(
        symbol: 'TWII',
        name: '台灣加權',
        value: 22345.67,
        change: 123.45,
        changePercent: 0.56,
      ));
    }
    
    return indices;
  }

  // 取得投資建議
  Future<InvestmentAdvice?> getAdvice(String symbol) async {
    // 簡單的建議邏輯（實際應用需要更複雜的分析）
    final stock = await getStock(symbol);
    if (stock == null) return null;

    // 基於價格變動給出建議
    AdviceAction action;
    int confidence;
    List<AdviceReason> reasons = [];

    if (stock.changePercent > 2) {
      action = AdviceAction.hold;
      confidence = 60;
      reasons.add(const AdviceReason(
        type: ReasonType.technical,
        description: '股價短期漲幅較大，建議觀望等待回調',
        impact: ReasonImpact.neutral,
      ));
    } else if (stock.changePercent < -2) {
      action = AdviceAction.buy;
      confidence = 70;
      reasons.add(const AdviceReason(
        type: ReasonType.technical,
        description: '股價出現回調，可能是進場機會',
        impact: ReasonImpact.positive,
      ));
    } else {
      action = AdviceAction.hold;
      confidence = 50;
      reasons.add(const AdviceReason(
        type: ReasonType.technical,
        description: '股價波動在正常範圍內，維持觀望',
        impact: ReasonImpact.neutral,
      ));
    }

    // 添加更多分析理由
    reasons.add(const AdviceReason(
      type: ReasonType.fundamental,
      description: '公司基本面穩健，長期投資價值良好',
      impact: ReasonImpact.positive,
    ));

    return InvestmentAdvice(
      id: '${symbol}_${DateTime.now().millisecondsSinceEpoch}',
      symbol: symbol,
      stockName: stock.name,
      action: action,
      confidence: confidence,
      targetPrice: action == AdviceAction.buy ? stock.price * 1.15 : null,
      stopLoss: action == AdviceAction.buy ? stock.price * 0.95 : null,
      currentPrice: stock.price,
      reasons: reasons,
      riskLevel: RiskLevel.medium,
      suitableFor: ['moderate'],
      generatedAt: DateTime.now(),
      validUntil: DateTime.now().add(const Duration(days: 7)),
    );
  }

  // 取得 K 線資料
  Future<List<CandleData>> getChartData(String symbol) async {
    // 台股使用 TWSE API
    if (getMarketType(symbol) == MarketType.tw) {
      try {
        final data = await _twseService.getHistoricalData(symbol);
        return data.isNotEmpty ? data : _getMockChartData();
      } catch (e) {
        print('Error fetching TW chart data: $e');
        return _getMockChartData();
      }
    }
    
    // 美股使用 Alpha Vantage
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?function=TIME_SERIES_DAILY&symbol=$symbol&apikey=$_apiKey&outputsize=compact'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timeSeries = data['Time Series (Daily)'] as Map<String, dynamic>?;

        if (timeSeries != null) {
          final candles = <CandleData>[];
          final entries = timeSeries.entries.take(30).toList();

          for (final entry in entries.reversed) {
            final date = DateTime.parse(entry.key);
            final values = entry.value as Map<String, dynamic>;

            candles.add(CandleData(
              date: date,
              open: double.parse(values['1. open']),
              high: double.parse(values['2. high']),
              low: double.parse(values['3. low']),
              close: double.parse(values['4. close']),
              volume: int.parse(values['5. volume']),
            ));
          }
          return candles;
        }
      }
      
      return _getMockChartData();
    } catch (e) {
      print('Error fetching chart data: $e');
      return _getMockChartData();
    }
  }

  // 檢查是否在自選股中
  Future<bool> isInWatchlist(String symbol) async {
    try {
      final doc = await _watchlistCollection.doc(symbol).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  // 加入自選股
  Future<void> addToWatchlist(String symbol) async {
    await _watchlistCollection.doc(symbol).set({
      'symbol': symbol,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  // 從自選股移除
  Future<void> removeFromWatchlist(String symbol) async {
    await _watchlistCollection.doc(symbol).delete();
  }

  // === 模擬資料 ===

  List<Stock> _getMockWatchlist() {
    return [
      Stock(
        symbol: 'AAPL',
        name: 'Apple Inc.',
        exchange: 'NASDAQ',
        price: 178.56,
        change: 2.34,
        changePercent: 1.33,
        open: 176.22,
        high: 179.88,
        low: 175.50,
        volume: 52340000,
        marketCap: 2780000000000,
        peRatio: 28.5,
        dividendYield: 0.52,
        updatedAt: DateTime.now(),
      ),
      Stock(
        symbol: 'GOOGL',
        name: 'Alphabet Inc.',
        exchange: 'NASDAQ',
        price: 141.23,
        change: -1.56,
        changePercent: -1.09,
        open: 142.79,
        high: 143.50,
        low: 140.80,
        volume: 28560000,
        marketCap: 1780000000000,
        peRatio: 24.3,
        updatedAt: DateTime.now(),
      ),
      Stock(
        symbol: 'TSLA',
        name: 'Tesla, Inc.',
        exchange: 'NASDAQ',
        price: 245.67,
        change: 5.89,
        changePercent: 2.46,
        open: 239.78,
        high: 248.90,
        low: 238.50,
        volume: 98760000,
        marketCap: 780000000000,
        peRatio: 62.1,
        updatedAt: DateTime.now(),
      ),
    ];
  }

  Stock _getMockStock(String symbol) {
    final mockStocks = {
      'AAPL': Stock(
        symbol: 'AAPL',
        name: 'Apple Inc.',
        exchange: 'NASDAQ',
        price: 178.56,
        change: 2.34,
        changePercent: 1.33,
        open: 176.22,
        high: 179.88,
        low: 175.50,
        volume: 52340000,
        marketCap: 2780000000000,
        peRatio: 28.5,
        dividendYield: 0.52,
        updatedAt: DateTime.now(),
      ),
      'GOOGL': Stock(
        symbol: 'GOOGL',
        name: 'Alphabet Inc.',
        exchange: 'NASDAQ',
        price: 141.23,
        change: -1.56,
        changePercent: -1.09,
        open: 142.79,
        high: 143.50,
        low: 140.80,
        volume: 28560000,
        marketCap: 1780000000000,
        peRatio: 24.3,
        updatedAt: DateTime.now(),
      ),
      'TSLA': Stock(
        symbol: 'TSLA',
        name: 'Tesla, Inc.',
        exchange: 'NASDAQ',
        price: 245.67,
        change: 5.89,
        changePercent: 2.46,
        open: 239.78,
        high: 248.90,
        low: 238.50,
        volume: 98760000,
        marketCap: 780000000000,
        peRatio: 62.1,
        updatedAt: DateTime.now(),
      ),
      'NVDA': Stock(
        symbol: 'NVDA',
        name: 'NVIDIA Corporation',
        exchange: 'NASDAQ',
        price: 875.34,
        change: 12.45,
        changePercent: 1.44,
        open: 862.89,
        high: 880.50,
        low: 860.20,
        volume: 45670000,
        marketCap: 2160000000000,
        peRatio: 65.2,
        dividendYield: 0.02,
        updatedAt: DateTime.now(),
      ),
    };

    return mockStocks[symbol] ?? Stock(
      symbol: symbol,
      name: symbol,
      exchange: 'UNKNOWN',
      price: 100.00,
      change: 0,
      changePercent: 0,
      open: 100.00,
      high: 100.00,
      low: 100.00,
      volume: 0,
      updatedAt: DateTime.now(),
    );
  }

  // 台股模擬資料
  Stock _getMockTwStock(String symbol) {
    final mockTwStocks = {
      '2330': Stock(
        symbol: '2330',
        name: '台積電',
        exchange: 'TWSE',
        price: 1045.00,
        change: 15.00,
        changePercent: 1.46,
        open: 1030.00,
        high: 1050.00,
        low: 1025.00,
        volume: 28500000,
        marketCap: 27100000000000,
        peRatio: 28.5,
        dividendYield: 1.34,
        updatedAt: DateTime.now(),
      ),
      '2317': Stock(
        symbol: '2317',
        name: '鴻海',
        exchange: 'TWSE',
        price: 178.50,
        change: 2.50,
        changePercent: 1.42,
        open: 176.00,
        high: 179.50,
        low: 175.50,
        volume: 45230000,
        marketCap: 2470000000000,
        peRatio: 12.3,
        dividendYield: 2.98,
        updatedAt: DateTime.now(),
      ),
      '2454': Stock(
        symbol: '2454',
        name: '聯發科',
        exchange: 'TWSE',
        price: 1385.00,
        change: -25.00,
        changePercent: -1.77,
        open: 1410.00,
        high: 1415.00,
        low: 1380.00,
        volume: 5680000,
        marketCap: 2200000000000,
        peRatio: 18.5,
        dividendYield: 3.25,
        updatedAt: DateTime.now(),
      ),
      '2881': Stock(
        symbol: '2881',
        name: '富邦金',
        exchange: 'TWSE',
        price: 85.60,
        change: 0.80,
        changePercent: 0.94,
        open: 84.80,
        high: 86.00,
        low: 84.50,
        volume: 32560000,
        marketCap: 1120000000000,
        peRatio: 11.2,
        dividendYield: 4.12,
        updatedAt: DateTime.now(),
      ),
      '2412': Stock(
        symbol: '2412',
        name: '中華電',
        exchange: 'TWSE',
        price: 125.50,
        change: 0.50,
        changePercent: 0.40,
        open: 125.00,
        high: 126.00,
        low: 124.50,
        volume: 8960000,
        marketCap: 975000000000,
        peRatio: 22.8,
        dividendYield: 3.98,
        updatedAt: DateTime.now(),
      ),
    };

    return mockTwStocks[symbol] ?? Stock(
      symbol: symbol,
      name: '未知股票',
      exchange: 'TWSE',
      price: 100.00,
      change: 0,
      changePercent: 0,
      open: 100.00,
      high: 100.00,
      low: 100.00,
      volume: 0,
      updatedAt: DateTime.now(),
    );
  }

  List<CandleData> _getMockChartData() {
    final now = DateTime.now();
    final data = <CandleData>[];
    double basePrice = 175.0;

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final variance = (i % 5 - 2) * 2.0;
      final open = basePrice + variance;
      final close = open + (i % 3 - 1) * 1.5;
      final high = (open > close ? open : close) + (i % 4) * 0.5;
      final low = (open < close ? open : close) - (i % 4) * 0.5;

      data.add(CandleData(
        date: date,
        open: open,
        high: high,
        low: low,
        close: close,
        volume: 50000000 + (i * 1000000),
      ));

      basePrice = close;
    }

    return data;
  }
}
