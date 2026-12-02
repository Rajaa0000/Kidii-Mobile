import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Push notifications for arrival, pickup and announcements.
/// Notification text carries no medical or sensitive detail (specification).
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _local = FlutterLocalNotificationsPlugin();
  bool _firebaseReady = false;

  static const _channel = AndroidNotificationChannel(
    'child_events', 'Arrivée et départ',
    description: 'Arrivée, départ et annonces', importance: Importance.high,
  );

  Future<void> init() async {
    await _local.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(requestAlertPermission: false),
    ));
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    try {
      await Firebase.initializeApp(); // needs google-services.json (see docs/ANDROID_SETUP.md)
      _firebaseReady = true;
      FirebaseMessaging.onMessage.listen(_showForeground);
    } catch (e) {
      debugPrint('Firebase not configured yet: $e');
    }
  }

  Future<String?> token() async => _firebaseReady ? FirebaseMessaging.instance.getToken() : null;

  Future<void> _showForeground(RemoteMessage m) async {
    final n = m.notification;
    if (n == null) return;
    await _local.show(
      m.hashCode, n.title, n.body,
      NotificationDetails(android: AndroidNotificationDetails(_channel.id, _channel.name, channelDescription: _channel.description, importance: Importance.high)),
    );
  }
}
