// lib/data/stock_list.dart
// 台股清單資料

class TwStockInfo {
  final String code;
  final String name;
  final String industry;
  final String market; // TWSE 或 OTC

  const TwStockInfo({
    required this.code,
    required this.name,
    required this.industry,
    required this.market,
  });
}

class TwStockList {
  // 依產業分類的熱門台股清單
  static const List<TwStockInfo> stocks = [
    // 半導體
    TwStockInfo(code: '2330', name: '台積電', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2303', name: '聯電', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2454', name: '聯發科', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '3034', name: '聯詠', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2379', name: '瑞昱', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '3008', name: '大立光', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2408', name: '南亞科', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '3711', name: '日月光投控', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2344', name: '華邦電', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '6488', name: '環球晶', industry: '半導體', market: 'OTC'),
    TwStockInfo(code: '5483', name: '中美晶', industry: '半導體', market: 'OTC'),
    TwStockInfo(code: '3105', name: '穩懋', industry: '半導體', market: 'OTC'),
    TwStockInfo(code: '6415', name: '矽力-KY', industry: '半導體', market: 'OTC'),
    TwStockInfo(code: '8046', name: '南電', industry: '半導體', market: 'TWSE'),
    TwStockInfo(code: '2449', name: '京元電子', industry: '半導體', market: 'TWSE'),

    // 電子代工/組裝
    TwStockInfo(code: '2317', name: '鴻海', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2382', name: '廣達', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '3231', name: '緯創', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2353', name: '宏碁', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2324', name: '仁寶', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2356', name: '英業達', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2357', name: '華碩', industry: '電腦', market: 'TWSE'),
    TwStockInfo(code: '2301', name: '光寶科', industry: '電子代工', market: 'TWSE'),

    // 電子零組件/PCB
    TwStockInfo(code: '2308', name: '台達電', industry: '電子零組件', market: 'TWSE'),
    TwStockInfo(code: '3037', name: '欣興', industry: 'PCB', market: 'TWSE'),
    TwStockInfo(code: '2474', name: '可成', industry: '電子零組件', market: 'TWSE'),
    TwStockInfo(code: '3017', name: '奇鋐', industry: '散熱', market: 'TWSE'),
    TwStockInfo(code: '6669', name: '緯穎', industry: '伺服器', market: 'TWSE'),
    TwStockInfo(code: '4938', name: '和碩', industry: '電子代工', market: 'TWSE'),
    TwStockInfo(code: '2327', name: '國巨', industry: '被動元件', market: 'TWSE'),
    TwStockInfo(code: '3044', name: '健鼎', industry: 'PCB', market: 'TWSE'),
    TwStockInfo(code: '2385', name: '群光', industry: '電子零組件', market: 'TWSE'),

    // 金融業
    TwStockInfo(code: '2881', name: '富邦金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2882', name: '國泰金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2891', name: '中信金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2886', name: '兆豐金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2884', name: '玉山金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2885', name: '元大金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2890', name: '永豐金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2892', name: '第一金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2883', name: '開發金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2880', name: '華南金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '5880', name: '合庫金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2887', name: '台新金', industry: '金融', market: 'TWSE'),
    TwStockInfo(code: '2888', name: '新光金', industry: '金融', market: 'TWSE'),

    // 傳產/塑化
    TwStockInfo(code: '1301', name: '台塑', industry: '塑化', market: 'TWSE'),
    TwStockInfo(code: '1303', name: '南亞', industry: '塑化', market: 'TWSE'),
    TwStockInfo(code: '1326', name: '台化', industry: '塑化', market: 'TWSE'),
    TwStockInfo(code: '6505', name: '台塑化', industry: '塑化', market: 'TWSE'),
    TwStockInfo(code: '1402', name: '遠東新', industry: '紡織', market: 'TWSE'),

    // 電信
    TwStockInfo(code: '2412', name: '中華電', industry: '電信', market: 'TWSE'),
    TwStockInfo(code: '3045', name: '台灣大', industry: '電信', market: 'TWSE'),
    TwStockInfo(code: '4904', name: '遠傳', industry: '電信', market: 'TWSE'),

    // 鋼鐵/金屬
    TwStockInfo(code: '2002', name: '中鋼', industry: '鋼鐵', market: 'TWSE'),
    TwStockInfo(code: '2027', name: '大成鋼', industry: '鋼鐵', market: 'TWSE'),
    TwStockInfo(code: '2014', name: '中鴻', industry: '鋼鐵', market: 'TWSE'),

    // 航運/物流
    TwStockInfo(code: '2603', name: '長榮', industry: '航運', market: 'TWSE'),
    TwStockInfo(code: '2609', name: '陽明', industry: '航運', market: 'TWSE'),
    TwStockInfo(code: '2615', name: '萬海', industry: '航運', market: 'TWSE'),
    TwStockInfo(code: '2610', name: '華航', industry: '航空', market: 'TWSE'),
    TwStockInfo(code: '2618', name: '長榮航', industry: '航空', market: 'TWSE'),

    // 食品/民生
    TwStockInfo(code: '1216', name: '統一', industry: '食品', market: 'TWSE'),
    TwStockInfo(code: '1101', name: '台泥', industry: '水泥', market: 'TWSE'),
    TwStockInfo(code: '1102', name: '亞泥', industry: '水泥', market: 'TWSE'),
    TwStockInfo(code: '9910', name: '豐泰', industry: '紡織', market: 'TWSE'),
    TwStockInfo(code: '1227', name: '佳格', industry: '食品', market: 'TWSE'),
    TwStockInfo(code: '2912', name: '統一超', industry: '零售', market: 'TWSE'),
    TwStockInfo(code: '2207', name: '和泰車', industry: '汽車', market: 'TWSE'),

    // 生技醫療
    TwStockInfo(code: '4743', name: '合一', industry: '生技', market: 'OTC'),
    TwStockInfo(code: '6446', name: '藥華藥', industry: '生技', market: 'OTC'),
    TwStockInfo(code: '4142', name: '國光生', industry: '生技', market: 'OTC'),
    TwStockInfo(code: '1795', name: '美時', industry: '製藥', market: 'TWSE'),

    // 電商/網路
    TwStockInfo(code: '8454', name: '富邦媒', industry: '電商', market: 'OTC'),
    TwStockInfo(code: '8044', name: '網家', industry: '電商', market: 'OTC'),

    // 光電/面板
    TwStockInfo(code: '2409', name: '友達', industry: '面板', market: 'TWSE'),
    TwStockInfo(code: '3481', name: '群創', industry: '面板', market: 'TWSE'),
    TwStockInfo(code: '2340', name: '光磊', industry: '光電', market: 'TWSE'),

    // AI/雲端相關
    TwStockInfo(code: '2376', name: '技嘉', industry: 'AI伺服器', market: 'TWSE'),
    TwStockInfo(code: '3036', name: '文曄', industry: 'IC通路', market: 'TWSE'),
    TwStockInfo(code: '2395', name: '研華', industry: '工業電腦', market: 'TWSE'),
    TwStockInfo(code: '3533', name: '嘉澤', industry: '連接器', market: 'TWSE'),
    TwStockInfo(code: '6239', name: '力成', industry: '封測', market: 'TWSE'),

    // ETF
    TwStockInfo(code: '0050', name: '元大台灣50', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '0056', name: '元大高股息', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '00878', name: '國泰永續高股息', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '00713', name: '元大台灣高息低波', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '00919', name: '群益台灣精選高息', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '00929', name: '復華台灣科技優息', industry: 'ETF', market: 'TWSE'),
    TwStockInfo(code: '006208', name: '富邦台50', industry: 'ETF', market: 'TWSE'),
  ];

  // 依產業分類
  static Map<String, List<TwStockInfo>> get stocksByIndustry {
    final map = <String, List<TwStockInfo>>{};
    for (final stock in stocks) {
      map.putIfAbsent(stock.industry, () => []);
      map[stock.industry]!.add(stock);
    }
    return map;
  }

  // 取得所有產業列表
  static List<String> get industries {
    return stocksByIndustry.keys.toList()..sort();
  }

  // 搜尋股票（支援模糊比對）
  static List<TwStockInfo> search(String query) {
    if (query.isEmpty) return [];
    
    final queryLower = query.toLowerCase();
    final results = <TwStockInfo>[];
    
    for (final stock in stocks) {
      // 代碼完全匹配優先
      if (stock.code == query) {
        results.insert(0, stock);
        continue;
      }
      
      // 代碼開頭匹配
      if (stock.code.startsWith(query)) {
        results.add(stock);
        continue;
      }
      
      // 名稱包含
      if (stock.name.toLowerCase().contains(queryLower)) {
        results.add(stock);
        continue;
      }
      
      // 產業包含
      if (stock.industry.toLowerCase().contains(queryLower)) {
        results.add(stock);
        continue;
      }
    }
    
    return results;
  }

  // 根據代碼查找股票資訊
  static TwStockInfo? findByCode(String code) {
    try {
      return stocks.firstWhere((s) => s.code == code);
    } catch (e) {
      return null;
    }
  }

  // 取得特定產業的股票
  static List<TwStockInfo> getByIndustry(String industry) {
    return stocks.where((s) => s.industry == industry).toList();
  }

  // 取得熱門股票（前20）
  static List<TwStockInfo> get popularStocks {
    return stocks.take(20).toList();
  }
}
