import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  Future<void> initialize() async {
    try {
      await _requestPermission();
      await _getToken();
      _setupTokenRefresh();
      await setupMessageHandlers();
    } catch (e) {
      debugPrint('Erreur initialisation notifications: $e');
    }
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      criticalAlert: true,
    );

    debugPrint('Statut permission notifications: ${settings.authorizationStatus}');
  }

  Future<String?> getToken() async {
    return _fcmToken;
  }

  Future<void> _getToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      debugPrint('FCM Token: $_fcmToken');

      final user = FirebaseAuth.instance.currentUser;
      if (user != null && _fcmToken != null) {
        await saveTokenToFirestore(user.uid);
      }
    } catch (e) {
      debugPrint('Erreur recuperation token: $e');
    }
  }

  void _setupTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        saveTokenToFirestore(user.uid);
      }
    });
  }

  Future<void> saveTokenToFirestore(String userId) async {
    try {
      if (_fcmToken == null) return;

      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fcmToken': _fcmToken,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Erreur sauvegarde token: $e');
    }
  }

  Future<void> setupMessageHandlers() async {
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Message recu en foreground: ${message.notification?.title}');
    _navigateBasedOnData(message.data);
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message ouvert depuis notification: ${message.notification?.title}');
    _navigateBasedOnData(message.data);
  }

  void _navigateBasedOnData(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    switch (type) {
      case 'reservation':
        final bookingId = data['bookingId'] as String?;
        if (bookingId != null) {
          debugPrint('Naviguer vers reservation: $bookingId');
        }
        break;
      case 'message':
        debugPrint('Naviguer vers messages');
        break;
      case 'payment':
        debugPrint('Naviguer vers paiement');
        break;
      case 'promotion':
        debugPrint('Naviguer vers promotions');
        break;
      default:
        debugPrint('Type de notification inconnu: $type');
    }
  }
}
