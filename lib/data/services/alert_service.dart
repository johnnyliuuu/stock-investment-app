// lib/data/services/alert_service.dart
// 價格警報服務

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/price_alert.dart';
import 'auth_service.dart';

class AlertService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // 取得用戶警報集合路徑
  CollectionReference<Map<String, dynamic>> get _alertsCollection {
    final uid = _authService.uid;
    if (uid == null) {
      throw Exception('用戶未登入');
    }
    return _firestore.collection('users').doc(uid).collection('alerts');
  }

  // 取得所有警報
  Future<List<PriceAlert>> getAlerts() async {
    try {
      final snapshot = await _alertsCollection
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => PriceAlert.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error getting alerts: $e');
      return [];
    }
  }

  // 取得特定股票的警報
  Future<List<PriceAlert>> getAlertsForStock(String symbol) async {
    try {
      final snapshot = await _alertsCollection
          .where('symbol', isEqualTo: symbol)
          .get();

      return snapshot.docs
          .map((doc) => PriceAlert.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error getting alerts for stock: $e');
      return [];
    }
  }

  // 取得啟用中的警報
  Future<List<PriceAlert>> getEnabledAlerts() async {
    try {
      final snapshot = await _alertsCollection
          .where('isEnabled', isEqualTo: true)
          .where('isTriggered', isEqualTo: false)
          .get();

      return snapshot.docs
          .map((doc) => PriceAlert.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error getting enabled alerts: $e');
      return [];
    }
  }

  // 建立警報
  Future<String> createAlert(PriceAlert alert) async {
    try {
      final docRef = await _alertsCollection.add(alert.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error creating alert: $e');
      rethrow;
    }
  }

  // 更新警報
  Future<void> updateAlert(PriceAlert alert) async {
    try {
      await _alertsCollection.doc(alert.id).update(alert.toFirestore());
    } catch (e) {
      print('Error updating alert: $e');
      rethrow;
    }
  }

  // 刪除警報
  Future<void> deleteAlert(String alertId) async {
    try {
      await _alertsCollection.doc(alertId).delete();
    } catch (e) {
      print('Error deleting alert: $e');
      rethrow;
    }
  }

  // 切換警報啟用狀態
  Future<void> toggleAlert(String alertId, bool isEnabled) async {
    try {
      await _alertsCollection.doc(alertId).update({
        'isEnabled': isEnabled,
      });
    } catch (e) {
      print('Error toggling alert: $e');
      rethrow;
    }
  }

  // 標記警報已觸發
  Future<void> markAsTriggered(String alertId) async {
    try {
      await _alertsCollection.doc(alertId).update({
        'isTriggered': true,
        'triggeredAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error marking alert as triggered: $e');
      rethrow;
    }
  }

  // 重設已觸發的警報
  Future<void> resetTriggeredAlert(String alertId) async {
    try {
      await _alertsCollection.doc(alertId).update({
        'isTriggered': false,
        'triggeredAt': null,
      });
    } catch (e) {
      print('Error resetting triggered alert: $e');
      rethrow;
    }
  }

  // 監聽警報變化（即時串流）
  Stream<List<PriceAlert>> watchAlerts() {
    return _alertsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PriceAlert.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // 檢查價格是否觸發警報
  bool checkAlertTriggered(PriceAlert alert, double currentPrice, double? previousClose) {
    switch (alert.type) {
      case AlertType.above:
        return currentPrice >= alert.targetPrice;
      case AlertType.below:
        return currentPrice <= alert.targetPrice;
      case AlertType.percentUp:
        if (previousClose == null || previousClose == 0) return false;
        final percentChange = ((currentPrice - previousClose) / previousClose) * 100;
        return percentChange >= alert.targetPrice;
      case AlertType.percentDown:
        if (previousClose == null || previousClose == 0) return false;
        final percentChange = ((previousClose - currentPrice) / previousClose) * 100;
        return percentChange >= alert.targetPrice;
    }
  }

  // 刪除特定股票的所有警報
  Future<void> deleteAlertsForStock(String symbol) async {
    try {
      final snapshot = await _alertsCollection
          .where('symbol', isEqualTo: symbol)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error deleting alerts for stock: $e');
      rethrow;
    }
  }
}
