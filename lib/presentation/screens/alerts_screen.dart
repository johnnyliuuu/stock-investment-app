// lib/presentation/screens/alerts_screen.dart
// 價格警報管理頁面

import 'package:flutter/material.dart';
import '../../domain/entities/price_alert.dart';
import '../../data/services/alert_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final AlertService _alertService = AlertService();
  List<PriceAlert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);
    try {
      final alerts = await _alertService.getAlerts();
      setState(() {
        _alerts = alerts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('載入失敗: $e')),
        );
      }
    }
  }

  Future<void> _deleteAlert(PriceAlert alert) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('刪除警報'),
        content: Text('確定要刪除 ${alert.stockName} 的警報嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('刪除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _alertService.deleteAlert(alert.id);
        _loadAlerts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已刪除警報')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('刪除失敗: $e')),
          );
        }
      }
    }
  }

  Future<void> _toggleAlert(PriceAlert alert) async {
    try {
      await _alertService.toggleAlert(alert.id, !alert.isEnabled);
      _loadAlerts();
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
        title: const Text('價格警報'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAlerts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? _buildEmptyState()
              : _buildAlertsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '尚未設定價格警報',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '前往股票詳情頁設定警報',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsList() {
    // 分組：啟用中 / 已觸發 / 已停用
    final enabledAlerts = _alerts.where((a) => a.isEnabled && !a.isTriggered).toList();
    final triggeredAlerts = _alerts.where((a) => a.isTriggered).toList();
    final disabledAlerts = _alerts.where((a) => !a.isEnabled && !a.isTriggered).toList();

    return RefreshIndicator(
      onRefresh: _loadAlerts,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 啟用中的警報
          if (enabledAlerts.isNotEmpty) ...[
            _buildSectionHeader('啟用中', Icons.notifications_active, Colors.blue),
            ...enabledAlerts.map((alert) => _buildAlertCard(alert)),
            const SizedBox(height: 16),
          ],

          // 已觸發的警報
          if (triggeredAlerts.isNotEmpty) ...[
            _buildSectionHeader('已觸發', Icons.notification_important, Colors.orange),
            ...triggeredAlerts.map((alert) => _buildAlertCard(alert)),
            const SizedBox(height: 16),
          ],

          // 已停用的警報
          if (disabledAlerts.isNotEmpty) ...[
            _buildSectionHeader('已停用', Icons.notifications_paused, Colors.grey),
            ...disabledAlerts.map((alert) => _buildAlertCard(alert)),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(PriceAlert alert) {
    final isActive = alert.isEnabled && !alert.isTriggered;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.grey[200],
          child: Text(
            alert.typeIcon,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Row(
          children: [
            Text(
              alert.symbol,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Text(
              alert.stockName,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(alert.conditionText),
            if (alert.isTriggered && alert.triggeredAt != null) ...[
              const SizedBox(height: 2),
              Text(
                '觸發於 ${_formatDateTime(alert.triggeredAt!)}',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 啟用/停用開關
            Switch(
              value: alert.isEnabled,
              onChanged: (_) => _toggleAlert(alert),
            ),
            // 刪除按鈕
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.red[400],
              onPressed: () => _deleteAlert(alert),
            ),
          ],
        ),
        isThreeLine: alert.isTriggered,
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
