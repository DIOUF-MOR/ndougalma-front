import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  String? _fcmToken;
  List<RemoteMessage> _notifications = [];

  String? get fcmToken => _fcmToken;
  List<RemoteMessage> get notifications => _notifications;

  Future<void> initialize() async {
    await NotificationService.initialize();
    _fcmToken = await FirebaseMessaging.instance.getToken();
    
    // Écouter les messages en premier plan
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _notifications.insert(0, message);
      notifyListeners();
      
      // Afficher une notification locale
      NotificationService.showNotification(
        message.notification?.title ?? 'Nouvelle notification',
        message.notification?.body ?? '',
      );
    });
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }
}

// lib/services/notification_service.dart

