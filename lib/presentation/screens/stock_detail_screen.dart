import 'package:flutter/material.dart';
import '../../domain/entities/stock.dart';
import '../../domain/entities/advice.dart';
import '../../domain/entities/technical_indicators.dart' as tech;
import '../../data/services/stock_service.dart';
import '../../data/services/technical_analysis_service.dart';
import '../widgets/stock_chart.dart';
import '../widgets/advice_card.dart';
import '../widgets/alert_dialog_widget.dart';
import '../widgets/indicator_chart.dart';

class StockDetailScreen extends StatefulWidget {
  final String symbol;

  const StockDetailScreen({super.key, required this.symbol});

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> 
    with SingleTickerProviderStateMixin {
  final StockService _stockService = StockService();
  final TechnicalAnalysisService _technicalService = TechnicalAnalysisService();
  
  late TabController _tabController;
  
  Stock? _stock;
  InvestmentAdvice? _advice;
  List<CandleData> _chartData = [];
  tech.TechnicalIndicators? _indicators;
  bool _isLoading = true;
  bool _isInWatchlist = false;
  String? _error;

  bool get _isTwStock => RegExp(r'^\d{4,6}$').hasMatch(widget.symbol);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final futures = await Future.wait([
        _stockService.getStock(widget.symbol),
        _stockService.getAdvice(widget.symbol),
        _stockService.getChartData(widget.symbol),
        _stockService.isInWatchlist(widget.symbol),
      ]);

      final stock = futures[0] as Stock?;
      final chartData = futures[2] as List<CandleData>;

      // 計算技術指標
      tech.TechnicalIndicators? indicators;
      if (chartData.isNotEmpty) {
        indicators = _technicalService.calculateAll(chartData);
      }

      setState(() {
        _stock = stock;
        _advice = futures[1] as InvestmentAdvice?;
        _chartData = chartData;
        _isInWatchlist = futures[3] as bool;
        _indicators = indicators;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleWatchlist() async {
    try {
      if (_isInWatchlist) {
        await _stockService.removeFromWatchlist(widget.symbol);
      } else {
        await _stockService.addToWatchlist(widget.symbol);
      }
      setState(() {
        _isInWatchlist = !_isInWatchlist;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isInWatchlist ? '已加入自選股' : '已從自選股移除'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失敗: $e')),
        );
      }
    }
  }

  void _showSetAlertDialog() {
    if (_stock == null) return;
    
    showDialog(
      context: context,
      builder: (context) => SetAlertDialog(
        symbol: widget.symbol,
        stockName: _stock!.name,
        currentPrice: _stock!.price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.symbol),
        actions: [
          // 設定警報按鈕
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: '設定警報',
            onPressed: _stock != null ? _showSetAlertDialog : null,
          ),
          IconButton(
            icon: Icon(_isInWatchlist ? Icons.star : Icons.star_border),
            onPressed: _toggleWatchlist,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '概覽'),
            Tab(text: '技術分析'),
            Tab(text: '詳細資訊'),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            const Text('載入失敗'),
            const SizedBox(height: 8),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadData, child: const Text('重試')),
          ],
        ),
      );
    }

    if (_stock == null) {
      return const Center(child: Text('找不到股票資料'));
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildOverviewTab(),
        _buildTechnicalTab(),
        _buildDetailTab(),
      ],
    );
  }

  // 概覽 Tab
  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 股票基本資訊
          _buildStockHeader(),
          const SizedBox(height: 16),
          
          // 快捷操作
          _buildQuickActions(),
          const SizedBox(height: 24),

          // K線圖
          if (_chartData.isNotEmpty) ...[
            Text('走勢圖', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: StockChart(data: _chartData),
            ),
            const SizedBox(height: 24),
          ],

          // 投資建議
          if (_advice != null) ...[
            Text('投資建議', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AdviceCard(advice: _advice!),
          ],
        ],
      ),
    );
  }

  // 技術分析 Tab
  Widget _buildTechnicalTab() {
    if (_indicators == null || _chartData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暫無足夠數據進行技術分析'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 技術指標摘要
          _buildIndicatorSummary(),
          const SizedBox(height: 16),

          // 均線
          _buildMASection(),
          const SizedBox(height: 16),

          // RSI 圖表
          _buildIndicatorSection(
            title: 'RSI (14)',
            child: IndicatorChart(
              data: _indicators!.rsi14,
              chartData: _chartData,
              type: IndicatorType.rsi,
            ),
            description: _getRSIDescription(),
          ),
          const SizedBox(height: 16),

          // MACD 圖表
          _buildIndicatorSection(
            title: 'MACD (12, 26, 9)',
            child: IndicatorChart(
              data: _indicators!.macdLine,
              data2: _indicators!.signalLine,
              data3: _indicators!.histogram,
              chartData: _chartData,
              type: IndicatorType.macd,
            ),
            description: _getMACDDescription(),
          ),
          const SizedBox(height: 16),

          // 布林通道
          _buildIndicatorSection(
            title: '布林通道 (20, 2)',
            child: IndicatorChart(
              data: _indicators!.bollingerUpper,
              data2: _indicators!.bollingerMiddle,
              data3: _indicators!.bollingerLower,
              chartData: _chartData,
              type: IndicatorType.bollinger,
              prices: _chartData.map((c) => c.close).toList(),
            ),
            description: _getBollingerDescription(),
          ),
        ],
      ),
    );
  }

  // 詳細資訊 Tab
  Widget _buildDetailTab() {
    final stock = _stock!;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('價格資訊', style: Theme.of(context).textTheme.titleMedium),
                  const Divider(),
                  _buildInfoRow('開盤價', _formatPrice(stock.open)),
                  _buildInfoRow('最高價', _formatPrice(stock.high)),
                  _buildInfoRow('最低價', _formatPrice(stock.low)),
                  _buildInfoRow('收盤價', _formatPrice(stock.price)),
                  _buildInfoRow('漲跌', stock.formattedChange),
                  _buildInfoRow('漲跌幅', stock.formattedChangePercent),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('交易資訊', style: Theme.of(context).textTheme.titleMedium),
                  const Divider(),
                  _buildInfoRow('成交量', _isTwStock ? _formatTwVolume(stock.volume) : _formatVolume(stock.volume)),
                  if (stock.marketCap != null)
                    _buildInfoRow('市值', _formatMarketCap(stock.marketCap!)),
                  if (stock.peRatio != null)
                    _buildInfoRow('本益比', stock.peRatio!.toStringAsFixed(2)),
                  if (stock.dividendYield != null)
                    _buildInfoRow('殖利率', '${stock.dividendYield!.toStringAsFixed(2)}%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '更新時間: ${_formatDateTime(stock.updatedAt)}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockHeader() {
    final stock = _stock!;
    final priceColor = stock.isPositive ? Colors.green : Colors.red;
    final isLimitUp = _isTwStock && stock.changePercent >= 9.5;
    final isLimitDown = _isTwStock && stock.changePercent <= -9.5;

    return Card(
      child: Container(
        decoration: isLimitUp || isLimitDown
            ? BoxDecoration(
                border: Border.all(
                  color: isLimitUp ? Colors.red : Colors.green,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                stock.name,
                                style: Theme.of(context).textTheme.titleLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isLimitUp) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '漲停',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                            if (isLimitDown) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '跌停',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${stock.symbol} · ${stock.exchange}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                            if (_isTwStock) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: stock.exchange == 'OTC' 
                                      ? Colors.purple.withOpacity(0.1)
                                      : Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  stock.exchange == 'OTC' ? '上櫃' : '上市',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: stock.exchange == 'OTC' 
                                        ? Colors.purple 
                                        : Colors.blue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _isTwStock 
                        ? stock.price.toStringAsFixed(2)
                        : stock.formattedPrice,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_isTwStock) ...[
                    const SizedBox(width: 4),
                    Text(
                      '元',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: priceColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          stock.isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 16,
                          color: priceColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${stock.formattedChange} (${stock.formattedChangePercent})',
                          style: TextStyle(
                            color: priceColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showSetAlertDialog,
            icon: const Icon(Icons.notifications_outlined),
            label: const Text('設定警報'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _toggleWatchlist,
            icon: Icon(_isInWatchlist ? Icons.star : Icons.star_border),
            label: Text(_isInWatchlist ? '已加自選' : '加入自選'),
          ),
        ),
      ],
    );
  }

  Widget _buildIndicatorSummary() {
    if (_indicators == null) return const SizedBox.shrink();

    final latestRsi = _indicators!.rsi14.isNotEmpty ? _indicators!.rsi14.last : null;
    final latestMacd = _indicators!.macdLine.isNotEmpty ? _indicators!.macdLine.last : null;
    final latestSignal = _indicators!.signalLine.isNotEmpty ? _indicators!.signalLine.last : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('技術指標摘要', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            if (latestRsi != null)
              _buildSummaryRow(
                'RSI (14)',
                latestRsi.toStringAsFixed(2),
                _getRSISignal(latestRsi),
              ),
            if (latestMacd != null && latestSignal != null)
              _buildSummaryRow(
                'MACD',
                (latestMacd - latestSignal).toStringAsFixed(4),
                _getMACDSignal(latestMacd, latestSignal),
              ),
            _buildSummaryRow(
              '均線排列',
              _getMAArrangement(),
              _getMASignal(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Widget signal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Row(
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              signal,
            ],
          ),
        ],
      ),
    );
  }

  Widget _getRSISignal(double rsi) {
    if (rsi >= 70) {
      return _buildSignalChip('超買', Colors.red);
    } else if (rsi <= 30) {
      return _buildSignalChip('超賣', Colors.green);
    }
    return _buildSignalChip('中性', Colors.grey);
  }

  Widget _getMACDSignal(double macd, double signal) {
    if (macd > signal) {
      return _buildSignalChip('多頭', Colors.green);
    } else if (macd < signal) {
      return _buildSignalChip('空頭', Colors.red);
    }
    return _buildSignalChip('中性', Colors.grey);
  }

  String _getMAArrangement() {
    if (_indicators == null) return '-';
    final ma5 = _indicators!.ma5.isNotEmpty ? _indicators!.ma5.last : 0;
    final ma10 = _indicators!.ma10.isNotEmpty ? _indicators!.ma10.last : 0;
    final ma20 = _indicators!.ma20.isNotEmpty ? _indicators!.ma20.last : 0;

    if (ma5 > ma10 && ma10 > ma20) {
      return '多頭排列';
    } else if (ma5 < ma10 && ma10 < ma20) {
      return '空頭排列';
    }
    return '整理格局';
  }

  Widget _getMASignal() {
    final arrangement = _getMAArrangement();
    if (arrangement == '多頭排列') {
      return _buildSignalChip('買入', Colors.green);
    } else if (arrangement == '空頭排列') {
      return _buildSignalChip('賣出', Colors.red);
    }
    return _buildSignalChip('觀望', Colors.orange);
  }

  Widget _buildSignalChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildMASection() {
    if (_indicators == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('移動平均線', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            _buildMARow('MA5', _indicators!.ma5.isNotEmpty ? _indicators!.ma5.last : null, Colors.blue),
            _buildMARow('MA10', _indicators!.ma10.isNotEmpty ? _indicators!.ma10.last : null, Colors.orange),
            _buildMARow('MA20', _indicators!.ma20.isNotEmpty ? _indicators!.ma20.last : null, Colors.purple),
            _buildMARow('MA60', _indicators!.ma60.isNotEmpty ? _indicators!.ma60.last : null, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildMARow(String label, double? value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text(
            value != null ? value.toStringAsFixed(2) : '-',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorSection({
    required String title,
    required Widget child,
    required String description,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(height: 150, child: child),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, size: 20, color: Colors.amber[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getRSIDescription() {
    if (_indicators == null || _indicators!.rsi14.isEmpty) return '數據不足';
    final rsi = _indicators!.rsi14.last;
    if (rsi >= 70) {
      return 'RSI 高於 70，進入超買區，股價可能回調';
    } else if (rsi <= 30) {
      return 'RSI 低於 30，進入超賣區，股價可能反彈';
    } else if (rsi >= 50) {
      return 'RSI 位於中性偏強區域，多方略佔優勢';
    }
    return 'RSI 位於中性偏弱區域，空方略佔優勢';
  }

  String _getMACDDescription() {
    if (_indicators == null || _indicators!.macdLine.isEmpty) return '數據不足';
    final macd = _indicators!.macdLine.last;
    final signal = _indicators!.signalLine.isNotEmpty ? _indicators!.signalLine.last : 0;
    final histogram = macd - signal;
    
    if (histogram > 0 && macd > 0) {
      return 'MACD 多頭格局，DIF 在 DEA 上方，動能強勢';
    } else if (histogram > 0 && macd < 0) {
      return 'MACD 即將黃金交叉，注意買入訊號';
    } else if (histogram < 0 && macd > 0) {
      return 'MACD 即將死亡交叉，注意賣出訊號';
    }
    return 'MACD 空頭格局，DIF 在 DEA 下方，動能偏弱';
  }

  String _getBollingerDescription() {
    if (_indicators == null || _chartData.isEmpty) return '數據不足';
    final price = _chartData.last.close;
    final upper = _indicators!.bollingerUpper.isNotEmpty ? _indicators!.bollingerUpper.last : 0;
    final lower = _indicators!.bollingerLower.isNotEmpty ? _indicators!.bollingerLower.last : 0;
    final middle = _indicators!.bollingerMiddle.isNotEmpty ? _indicators!.bollingerMiddle.last : 0;
    
    if (price >= upper) {
      return '股價觸及上軌，可能面臨壓力或突破';
    } else if (price <= lower) {
      return '股價觸及下軌，可能面臨支撐或破底';
    } else if (price > middle) {
      return '股價在中軌上方運行，偏多格局';
    }
    return '股價在中軌下方運行，偏空格局';
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (_isTwStock) {
      return '${price.toStringAsFixed(2)} 元';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  String _formatDateTime(DateTime time) {
    return '${time.year}/${time.month}/${time.day} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatVolume(int volume) {
    if (volume >= 1000000000) {
      return '${(volume / 1000000000).toStringAsFixed(2)}B';
    } else if (volume >= 1000000) {
      return '${(volume / 1000000).toStringAsFixed(2)}M';
    } else if (volume >= 1000) {
      return '${(volume / 1000).toStringAsFixed(2)}K';
    }
    return volume.toString();
  }

  String _formatTwVolume(int volume) {
    final lots = volume ~/ 1000;
    if (lots >= 10000) {
      return '${(lots / 10000).toStringAsFixed(1)} 萬張';
    } else if (lots >= 1000) {
      return '${(lots / 1000).toStringAsFixed(1)} 千張';
    }
    return '$lots 張';
  }

  String _formatMarketCap(double marketCap) {
    if (_isTwStock) {
      if (marketCap >= 1000000000000) {
        return '${(marketCap / 100000000).toStringAsFixed(0)} 億';
      } else if (marketCap >= 100000000) {
        return '${(marketCap / 100000000).toStringAsFixed(1)} 億';
      }
      return '${(marketCap / 10000).toStringAsFixed(0)} 萬';
    }
    if (marketCap >= 1000000000000) {
      return '\$${(marketCap / 1000000000000).toStringAsFixed(2)}T';
    } else if (marketCap >= 1000000000) {
      return '\$${(marketCap / 1000000000).toStringAsFixed(2)}B';
    } else if (marketCap >= 1000000) {
      return '\$${(marketCap / 1000000).toStringAsFixed(2)}M';
    }
    return '\$${marketCap.toStringAsFixed(0)}';
  }
}
