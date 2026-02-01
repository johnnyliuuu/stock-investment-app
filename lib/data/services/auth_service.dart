// lib/data/services/auth_service.dart
// Firebase 用戶認證服務

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 取得目前用戶
  User? get currentUser => _auth.currentUser;

  // 用戶狀態串流
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 取得用戶 UID
  String? get uid => _auth.currentUser?.uid;

  // 檢查是否已登入
  bool get isLoggedIn => _auth.currentUser != null;

  // Email/密碼註冊
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Email/密碼登入
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // 登出
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // 發送密碼重設郵件
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // 發送電子郵件驗證
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // 重新載入用戶資料
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  // 更新顯示名稱
  Future<void> updateDisplayName(String displayName) async {
    await _auth.currentUser?.updateDisplayName(displayName);
  }

  // 更新密碼
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // 刪除帳號
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // 處理 Firebase Auth 例外
  AuthException _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return AuthException('此電子郵件已被註冊');
      case 'invalid-email':
        return AuthException('電子郵件格式不正確');
      case 'operation-not-allowed':
        return AuthException('此登入方式未啟用');
      case 'weak-password':
        return AuthException('密碼強度不足，請使用至少 6 個字元');
      case 'user-disabled':
        return AuthException('此帳號已被停用');
      case 'user-not-found':
        return AuthException('找不到此帳號');
      case 'wrong-password':
        return AuthException('密碼錯誤');
      case 'invalid-credential':
        return AuthException('電子郵件或密碼錯誤');
      case 'too-many-requests':
        return AuthException('登入嘗試次數過多，請稍後再試');
      case 'requires-recent-login':
        return AuthException('請重新登入後再進行此操作');
      default:
        return AuthException('發生錯誤：${e.message ?? e.code}');
    }
  }
}

// 自定義認證例外
class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}
