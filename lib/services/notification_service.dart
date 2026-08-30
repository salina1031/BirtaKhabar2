import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/alert_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(settings);

    // Create high-importance channel for Android
    const channel = AndroidNotificationChannel(
      'alerts_channel',
      'Emergency Alerts',
      description: 'Critical local emergency notifications',
      importance: Importance.max,
    );
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    _initialized = true;
  }

  Future<void> showAlert(AlertModel alert) async {
    if (kIsWeb) {
      // Web: rely on SnackBar / in-app banner (handled by UI)
      return;
    }

    await init();

    // Respect user preference
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.data()?['notifyAlerts'] == false) return;
    } catch (_) {
      // If we can't read preference, still show the alert
    }

    await _notifications.show(
      alert.id.hashCode,
      alert.title,
      alert.description,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'alerts_channel',
          'Emergency Alerts',
          channelDescription: 'Critical local emergency notifications',
          importance: Importance.max,
          priority: Priority.high,
          color: alert.severityColor,
          styleInformation: BigTextStyleInformation(alert.description),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}
