import 'package:flutter/material.dart';
import '../../domain/entities/stock.dart';
import '../../data/services/stock_service.dart';
import '../../data/services/twse_service.dart';
import '../widgets/stock_card.dart';
import 'stock_detail_screen.dart';

class TwStockSearchScreen extends StatefulWidget {
  const TwStockSearchScreen({super.key});

  @override
  State<TwStockSearchScreen> createState() => _TwStockSearchScreenState();
}

class _TwStockSearchScreenState extends State<TwStockSearchScreen> {
  final TwseService _twseService = TwseService();
  final StockService _stockService = StockService();
  final TextEditingController _searchController = TextEditingController();
  
  List<StockSearchResult> _searchResults = [];
  List<Stock> _popularStocks = [];
  bool _isLoading = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadPopularStocks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPopularStocks() async {
    setState(() => _isLoading = true);
    try {
      final stocks = await _twseService.getPopularStocks();
      setState(() {
        _popularStocks = stocks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    try {
      final results = await _twseService.searchStocks(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('搜尋台股'),
      ),
      body: Column(
        children: [
          // 搜尋框
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '輸入股票代碼或名稱',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _search('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: _search,
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  // 如果是數字，直接跳轉到詳細頁
                  if (RegExp(r'^\d{4,6}$').hasMatch(value)) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StockDetailScreen(symbol: value),
                      ),
                    );
                  }
                }
              },
            ),
          ),

          // 內容區域
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // 顯示搜尋結果
    if (_searchController.text.isNotEmpty) {
      if (_isSearching) {
        return const Center(child: CircularProgressIndicator());
      }
      
      if (_searchResults.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                '找不到符合的股票',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                '試試直接輸入股票代碼',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final result = _searchResults[index];
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: result.exchange == 'OTC'
                    ? Colors.purple.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                result.exchange == 'OTC' ? '櫃' : '市',
                style: TextStyle(
                  color: result.exchange == 'OTC' ? Colors.purple : Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(result.name),
            subtitle: Text(result.symbol),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StockDetailScreen(symbol: result.symbol),
              ),
            ),
          );
        },
      );
    }

    // 顯示熱門股票
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '熱門台股',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_popularStocks.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.cloud_off, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('無法載入即時報價'),
                  const SizedBox(height: 8),
                  Text(
                    '可能是非交易時段或網路問題',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
            ),
          )
        else
          ...(_popularStocks.map((stock) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: StockCard(
              stock: stock,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StockDetailScreen(symbol: stock.symbol),
                ),
              ),
            ),
          ))),
      ],
    );
  }
}
