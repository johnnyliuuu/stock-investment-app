import 'package:flutter/material.dart';
import '../../domain/entities/stock.dart';
import '../../domain/entities/advice.dart';
import '../../data/services/stock_service.dart';
import '../widgets/stock_chart.dart';
import '../widgets/advice_card.dart';

class StockDetailScreen extends StatefulWidget {
  final String symbol;

  const StockDetailScreen({super.key, required this.symbol});

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  final StockService _stockService = StockService();
  Stock? _stock;
  InvestmentAdvice? _advice;
  List<CandleData> _chartData = [];
  bool _isLoading = true;
  bool _isInWatchlist = false;
  String? _error;

  bool get _isTwStock => RegExp(r'^\d{4,6}$').hasMatch(widget.symbol);

  @override
  void initState() {
    super.initState();
    _loadData();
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

      setState(() {
        _stock = futures[0] as Stock?;
        _advice = futures[1] as InvestmentAdvice?;
        _chartData = futures[2] as List<CandleData>;
        _isInWatchlist = futures[3] as bool;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.symbol),
        actions: [
          IconButton(
            icon: Icon(_isInWatchlist ? Icons.star : Icons.star_border),
            onPressed: _toggleWatchlist,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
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
            Text('載入失敗'),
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

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 股票基本資訊
          _buildStockHeader(),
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
            const SizedBox(height: 24),
          ],

          // 詳細資訊
          _buildDetailInfo(),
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
              const SizedBox(height: 8),
              Text(
                '更新時間: ${_formatTime(stock.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailInfo() {
    final stock = _stock!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('詳細資訊', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            _buildInfoRow('開盤價', _formatPrice(stock.open)),
            _buildInfoRow('最高價', _formatPrice(stock.high)),
            _buildInfoRow('最低價', _formatPrice(stock.low)),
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
    );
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

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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
    final lots = volume ~/ 1000; // 轉換成張
    if (lots >= 10000) {
      return '${(lots / 10000).toStringAsFixed(1)} 萬張';
    } else if (lots >= 1000) {
      return '${(lots / 1000).toStringAsFixed(1)} 千張';
    }
    return '$lots 張';
  }

  String _formatMarketCap(double marketCap) {
    if (_isTwStock) {
      // 台股用億為單位
      if (marketCap >= 1000000000000) {
        return '${(marketCap / 100000000).toStringAsFixed(0)} 億';
      } else if (marketCap >= 100000000) {
        return '${(marketCap / 100000000).toStringAsFixed(1)} 億';
      }
      return '${(marketCap / 10000).toStringAsFixed(0)} 萬';
    }
    // 美股用 T/B/M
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
