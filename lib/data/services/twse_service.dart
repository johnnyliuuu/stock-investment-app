// lib/data/services/twse_service.dart
// 台灣證券交易所 API 服務

import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../domain/entities/stock.dart';
import '../stock_list.dart';

class TwseService {
  static const String _baseUrl = 'https://mis.twse.com.tw/stock';
  static const String _apiUrl = 'https://www.twse.com.tw/exchangeReport';
  
  // Alpha Vantage API (用於美股搜尋)
  static const String _alphaVantageKey = 'YOUR_API_KEY';
  static const String _alphaVantageUrl = 'https://www.alphavantage.co/query';

  // 取得台股即時報價（盤中）
  // 股票代碼格式：tse_2330.tw（上市）或 otc_6488.tw（上櫃）
  Future<Stock?> getRealtimeQuote(String stockCode) async {
    try {
      // 判斷是上市還是上櫃
      final prefix = _isOtc(stockCode) ? 'otc' : 'tse';
      final symbol = '${prefix}_$stockCode.tw';
      
      final response = await http.get(
        Uri.parse('$_baseUrl/api/getStockInfo.jsp?ex_ch=$symbol&json=1'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final msgArray = data['msgArray'] as List?;
        
        if (msgArray != null && msgArray.isNotEmpty) {
          final quote = msgArray[0];
          return _parseRealtimeQuote(quote);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching TWSE realtime quote: $e');
      return null;
    }
  }

  // 取得多檔股票即時報價
  Future<List<Stock>> getMultipleQuotes(List<String> stockCodes) async {
    try {
      final symbols = stockCodes.map((code) {
        final prefix = _isOtc(code) ? 'otc' : 'tse';
        return '${prefix}_$code.tw';
      }).join('|');

      final response = await http.get(
        Uri.parse('$_baseUrl/api/getStockInfo.jsp?ex_ch=$symbols&json=1'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final msgArray = data['msgArray'] as List?;
        
        if (msgArray != null) {
          return msgArray
              .map((quote) => _parseRealtimeQuote(quote))
              .whereType<Stock>()
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching multiple TWSE quotes: $e');
      return [];
    }
  }

  // 取得台股加權指數
  Future<MarketIndex?> getTaiexIndex() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/getStockInfo.jsp?ex_ch=tse_t00.tw&json=1'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final msgArray = data['msgArray'] as List?;
        
        if (msgArray != null && msgArray.isNotEmpty) {
          final quote = msgArray[0];
          final price = double.tryParse(quote['z'] ?? '') ?? 0;
          final yesterday = double.tryParse(quote['y'] ?? '') ?? 0;
          final change = price - yesterday;
          final changePercent = yesterday > 0 ? (change / yesterday) * 100 : 0.0;

          return MarketIndex(
            symbol: 'TWII',
            name: '台灣加權指數',
            value: price,
            change: change,
            changePercent: changePercent.toDouble(),
          );
        }
      }
      return null;
    } catch (e) {
      print('Error fetching TAIEX: $e');
      return null;
    }
  }

  // 取得台股歷史資料（日K線）
  Future<List<CandleData>> getHistoricalData(String stockCode, {int months = 1}) async {
    try {
      final now = DateTime.now();
      final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}01';
      
      final response = await http.get(
        Uri.parse('$_apiUrl/STOCK_DAY?response=json&date=$dateStr&stockNo=$stockCode'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final dataList = data['data'] as List?;
        
        if (dataList != null) {
          return dataList.map((row) => _parseHistoricalRow(row)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching TWSE historical data: $e');
      return [];
    }
  }

  // 搜尋台股（從本地清單，支援模糊比對）
  Future<List<StockSearchResult>> searchStocks(String query) async {
    // 使用本地股票清單進行模糊搜尋
    final twResults = TwStockList.search(query);
    
    return twResults.map((stock) => StockSearchResult(
      symbol: stock.code,
      name: stock.name,
      exchange: stock.market,
      type: stock.industry == 'ETF' ? 'etf' : 'stock',
    )).toList();
  }

  // 搜尋美股（使用 Alpha Vantage SYMBOL_SEARCH API）
  Future<List<StockSearchResult>> searchUsStocks(String query) async {
    if (query.isEmpty || query.length < 1) return [];
    
    try {
      final response = await http.get(
        Uri.parse('$_alphaVantageUrl?function=SYMBOL_SEARCH&keywords=$query&apikey=$_alphaVantageKey'),
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'Mozilla/5.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final matches = data['bestMatches'] as List?;
        
        if (matches != null) {
          return matches.map((match) {
            final symbol = match['1. symbol'] ?? '';
            final name = match['2. name'] ?? '';
            final type = match['3. type'] ?? 'Equity';
            final region = match['4. region'] ?? '';
            
            return StockSearchResult(
              symbol: symbol,
              name: name,
              exchange: region,
              type: type.toLowerCase(),
            );
          }).where((r) => r.symbol.isNotEmpty).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error searching US stocks: $e');
      return [];
    }
  }

  // 綜合搜尋（台股 + 美股）
  Future<List<StockSearchResult>> searchAll(String query) async {
    if (query.isEmpty) return [];
    
    // 判斷查詢類型
    final isTwQuery = RegExp(r'^\d').hasMatch(query) || 
                      _containsChinese(query);
    
    if (isTwQuery) {
      // 台股搜尋
      return searchStocks(query);
    } else {
      // 美股搜尋
      final usResults = await searchUsStocks(query);
      if (usResults.isNotEmpty) {
        return usResults;
      }
      // 如果美股沒結果，也試試台股
      return searchStocks(query);
    }
  }

  // 檢查字串是否包含中文
  bool _containsChinese(String text) {
    return RegExp(r'[\u4e00-\u9fa5]').hasMatch(text);
  }

  // 取得台股完整清單（依產業分類）
  Map<String, List<StockSearchResult>> getStocksByIndustry() {
    final map = <String, List<StockSearchResult>>{};
    
    for (final entry in TwStockList.stocksByIndustry.entries) {
      map[entry.key] = entry.value.map((stock) => StockSearchResult(
        symbol: stock.code,
        name: stock.name,
        exchange: stock.market,
        type: stock.industry == 'ETF' ? 'etf' : 'stock',
      )).toList();
    }
    
    return map;
  }

  // 取得所有產業列表
  List<String> getIndustries() {
    return TwStockList.industries;
  }

  // 根據產業取得股票
  List<StockSearchResult> getStocksByIndustryName(String industry) {
    return TwStockList.getByIndustry(industry).map((stock) => StockSearchResult(
      symbol: stock.code,
      name: stock.name,
      exchange: stock.market,
      type: stock.industry == 'ETF' ? 'etf' : 'stock',
    )).toList();
  }

  // 取得熱門台股清單
  Future<List<Stock>> getPopularStocks() async {
    final popularCodes = TwStockList.popularStocks.take(10).map((s) => s.code).toList();
    return getMultipleQuotes(popularCodes);
  }

  // === 私有方法 ===

  Stock? _parseRealtimeQuote(Map<String, dynamic> quote) {
    try {
      final symbol = quote['c'] ?? '';
      final name = quote['n'] ?? symbol;
      final price = double.tryParse(quote['z'] ?? '') ?? 
                    double.tryParse(quote['l'] ?? '') ?? 0; // z=成交價, l=最低（如果沒成交）
      final yesterday = double.tryParse(quote['y'] ?? '') ?? 0;
      final open = double.tryParse(quote['o'] ?? '') ?? 0;
      final high = double.tryParse(quote['h'] ?? '') ?? 0;
      final low = double.tryParse(quote['l'] ?? '') ?? 0;
      final volume = int.tryParse(quote['v']?.replaceAll(',', '') ?? '') ?? 0;
      
      final change = price - yesterday;
      final changePercent = yesterday > 0 ? (change / yesterday) * 100 : 0.0;

      return Stock(
        symbol: symbol,
        name: name,
        exchange: _isOtc(symbol) ? 'OTC' : 'TWSE',
        price: price,
        change: change,
        changePercent: changePercent.toDouble(),
        open: open,
        high: high,
        low: low,
        volume: volume * 1000, // API 回傳的是張數，轉換成股數
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('Error parsing quote: $e');
      return null;
    }
  }

  CandleData _parseHistoricalRow(List<dynamic> row) {
    // row 格式: [日期, 成交股數, 成交金額, 開盤價, 最高價, 最低價, 收盤價, 漲跌價差, 成交筆數]
    final dateStr = row[0] as String; // 民國年格式：113/01/02
    final dateParts = dateStr.split('/');
    final year = int.parse(dateParts[0]) + 1911;
    final month = int.parse(dateParts[1]);
    final day = int.parse(dateParts[2]);

    return CandleData(
      date: DateTime(year, month, day),
      open: _parsePrice(row[3]),
      high: _parsePrice(row[4]),
      low: _parsePrice(row[5]),
      close: _parsePrice(row[6]),
      volume: _parseVolume(row[1]),
    );
  }

  double _parsePrice(dynamic value) {
    if (value == null || value == '--') return 0;
    return double.tryParse(value.toString().replaceAll(',', '')) ?? 0;
  }

  int _parseVolume(dynamic value) {
    if (value == null || value == '--') return 0;
    return int.tryParse(value.toString().replaceAll(',', '')) ?? 0;
  }

  // 判斷是否為上櫃股票（簡易判斷）
  bool _isOtc(String code) {
    // 上櫃股票通常是 4 碼數字，且部分以 3, 4, 5, 6, 8 開頭
    // 這是簡化判斷，實際應用需要完整清單
    if (code.length == 4) {
      final firstChar = code[0];
      return ['3', '4', '5', '6', '8'].contains(firstChar) && 
             int.tryParse(code) != null &&
             int.parse(code) >= 3000;
    }
    return false;
  }

  // 熱門台股清單（使用本地資料）
  List<Map<String, String>> _getPopularTwStocks() {
    return TwStockList.popularStocks.map((stock) => {
      'code': stock.code,
      'name': stock.name,
      'exchange': stock.market,
    }).toList();
  }
}

// 台股專用實體擴展
extension TwStockExtension on Stock {
  // 台股價格格式化（不需要美元符號）
  String get formattedTwPrice => price.toStringAsFixed(2);
  
  // 漲跌停判斷（簡易版，以 10% 為標準）
  bool get isLimitUp => changePercent >= 9.5;
  bool get isLimitDown => changePercent <= -9.5;
  
  // 台股成交量格式化（以張為單位）
  String get formattedTwVolume {
    final lots = volume ~/ 1000; // 轉換成張
    if (lots >= 10000) {
      return '${(lots / 10000).toStringAsFixed(1)}萬張';
    } else if (lots >= 1000) {
      return '${(lots / 1000).toStringAsFixed(1)}千張';
    }
    return '$lots張';
  }
}
