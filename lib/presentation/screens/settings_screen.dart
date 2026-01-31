import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notifications = true;
  String _defaultMarket = 'US';
  double _priceAlertThreshold = 5.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        children: [
          // 外觀設定
          _buildSectionHeader('外觀'),
          SwitchListTile(
            title: const Text('深色模式'),
            subtitle: const Text('跟隨系統設定'),
            value: _darkMode,
            onChanged: (value) {
              setState(() => _darkMode = value);
            },
          ),
          const Divider(),

          // 通知設定
          _buildSectionHeader('通知'),
          SwitchListTile(
            title: const Text('價格提醒'),
            subtitle: const Text('當股價達到設定條件時通知'),
            value: _notifications,
            onChanged: (value) {
              setState(() => _notifications = value);
            },
          ),
          ListTile(
            title: const Text('提醒門檻'),
            subtitle: Text('價格變動超過 ${_priceAlertThreshold.toStringAsFixed(1)}% 時通知'),
            trailing: SizedBox(
              width: 150,
              child: Slider(
                value: _priceAlertThreshold,
                min: 1,
                max: 20,
                divisions: 19,
                label: '${_priceAlertThreshold.toStringAsFixed(1)}%',
                onChanged: _notifications
                    ? (value) {
                        setState(() => _priceAlertThreshold = value);
                      }
                    : null,
              ),
            ),
          ),
          const Divider(),

          // 市場設定
          _buildSectionHeader('市場'),
          ListTile(
            title: const Text('預設市場'),
            subtitle: Text(_getMarketName(_defaultMarket)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showMarketSelector,
          ),
          const Divider(),

          // 資料設定
          _buildSectionHeader('資料'),
          ListTile(
            title: const Text('清除快取'),
            subtitle: const Text('清除本地暫存的股價資料'),
            leading: const Icon(Icons.delete_outline),
            onTap: _clearCache,
          ),
          ListTile(
            title: const Text('匯出自選股'),
            subtitle: const Text('匯出自選股清單'),
            leading: const Icon(Icons.download),
            onTap: _exportWatchlist,
          ),
          const Divider(),

          // 關於
          _buildSectionHeader('關於'),
          const ListTile(
            title: Text('版本'),
            subtitle: Text('1.0.0'),
            leading: Icon(Icons.info_outline),
          ),
          ListTile(
            title: const Text('隱私權政策'),
            leading: const Icon(Icons.privacy_tip_outlined),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // 開啟隱私權政策頁面
            },
          ),
          ListTile(
            title: const Text('使用條款'),
            leading: const Icon(Icons.description_outlined),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // 開啟使用條款頁面
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  String _getMarketName(String code) {
    switch (code) {
      case 'US':
        return '美國股市';
      case 'TW':
        return '台灣股市';
      case 'HK':
        return '香港股市';
      case 'CN':
        return '中國 A 股';
      default:
        return code;
    }
  }

  void _showMarketSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '選擇預設市場',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ...['US', 'TW', 'HK', 'CN'].map((market) => ListTile(
            title: Text(_getMarketName(market)),
            trailing: _defaultMarket == market
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              setState(() => _defaultMarket = market);
              Navigator.pop(context);
            },
          )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除快取'),
        content: const Text('確定要清除所有暫存資料嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('快取已清除')),
              );
            },
            child: const Text('確定'),
          ),
        ],
      ),
    );
  }

  void _exportWatchlist() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('匯出功能開發中...')),
    );
  }
}
