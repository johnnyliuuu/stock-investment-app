// lib/data/services/notification_service.dart
// 通知服務

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  // 取得 FCM Token
  String? get fcmToken => _fcmToken;

  // 初始化通知服務
  Future<void> initialize() async {
    try {
      // 請求通知權限
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('通知權限狀態: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        // 取得 FCM Token
        _fcmToken = await _messaging.getToken();
        debugPrint('FCM Token: $_fcmToken');

        // 監聽 Token 更新
        _messaging.onTokenRefresh.listen((token) {
          _fcmToken = token;
          debugPrint('FCM Token 更新: $token');
          // 可在此處將新 Token 上傳到伺服器
        });

        // 設定前景訊息處理
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // 設定背景點擊處理
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

        // 檢查是否從通知啟動
        final initialMessage = await _messaging.getInitialMessage();
        if (initialMessage != null) {
          _handleInitialMessage(initialMessage);
        }
      }
    } catch (e) {
      debugPrint('通知初始化失敗: $e');
    }
  }

  // 處理前景訊息
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('收到前景訊息: ${message.messageId}');
    debugPrint('標題: ${message.notification?.title}');
    debugPrint('內容: ${message.notification?.body}');
    debugPrint('資料: ${message.data}');

    // 可在此顯示本地通知或更新 UI
  }

  // 處理背景點擊
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('從通知開啟 App: ${message.messageId}');
    _navigateToScreen(message.data);
  }

  // 處理啟動訊息
  void _handleInitialMessage(RemoteMessage message) {
    debugPrint('從通知啟動 App: ${message.messageId}');
    _navigateToScreen(message.data);
  }

  // 根據通知資料導航
  void _navigateToScreen(Map<String, dynamic> data) {
    final type = data['type'];
    final symbol = data['symbol'];

    if (type == 'price_alert' && symbol != null) {
      // 導航到股票詳情頁
      debugPrint('導航到股票: $symbol');
      // 需要透過 NavigatorKey 或其他方式導航
    }
  }

  // 訂閱主題
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('已訂閱主題: $topic');
    } catch (e) {
      debugPrint('訂閱主題失敗: $e');
    }
  }

  // 取消訂閱主題
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('已取消訂閱主題: $topic');
    } catch (e) {
      debugPrint('取消訂閱主題失敗: $e');
    }
  }

  // 訂閱股票警報
  Future<void> subscribeToStockAlerts(String symbol) async {
    await subscribeToTopic('stock_$symbol');
  }

  // 取消訂閱股票警報
  Future<void> unsubscribeFromStockAlerts(String symbol) async {
    await unsubscribeFromTopic('stock_$symbol');
  }

  // 訂閱市場通知
  Future<void> subscribeToMarketUpdates() async {
    await subscribeToTopic('market_updates');
  }

  // 取消訂閱市場通知
  Future<void> unsubscribeFromMarketUpdates() async {
    await unsubscribeFromTopic('market_updates');
  }
}

// 背景訊息處理器（必須是頂層函數）
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('收到背景訊息: ${message.messageId}');
  // 可在此處理背景訊息
}
