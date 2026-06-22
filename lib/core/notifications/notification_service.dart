import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/product.dart';
import '../constants/app_strings.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);

    // Request permissions on Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  NotificationDetails get _notifDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          AppStrings.notificationChannelId,
          AppStrings.notificationChannelName,
          channelDescription: AppStrings.notificationChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFF2563EB),
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  Future<void> scheduleForProduct(
    Product product, {
    bool notify30d = true,
    bool notify7d = true,
    bool notify0d = true,
  }) async {
    // Cancel old notifications for this product first
    await cancelForProduct(product.id!);

    final expiry = tz.TZDateTime.from(product.expiryDate, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (notify30d) {
      final time30d = expiry.subtract(const Duration(days: 30));
      if (time30d.isAfter(now)) {
        await _schedule(
          id: _notifId(product.id!, 30),
          title: AppStrings.notificationTitle,
          body:
              "Your product '${product.name}' will expire in 30 days.",
          scheduledDate: time30d,
        );
      }
    }

    if (notify7d) {
      final time7d = expiry.subtract(const Duration(days: 7));
      if (time7d.isAfter(now)) {
        await _schedule(
          id: _notifId(product.id!, 7),
          title: AppStrings.notificationTitle,
          body:
              "Your product '${product.name}' will expire in 7 days.",
          scheduledDate: time7d,
        );
      }
    }

    if (notify0d) {
      if (expiry.isAfter(now)) {
        await _schedule(
          id: _notifId(product.id!, 0),
          title: AppStrings.notificationTitle,
          body:
              "'${product.name}' expires today! Time to use or replace it.",
          scheduledDate: expiry,
        );
      }
    }
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelForProduct(int productId) async {
    await _plugin.cancel(_notifId(productId, 30));
    await _plugin.cancel(_notifId(productId, 7));
    await _plugin.cancel(_notifId(productId, 0));
  }

  Future<void> cancelAll() async => await _plugin.cancelAll();

  /// Generates a unique notification ID from product ID + days offset
  int _notifId(int productId, int daysOffset) =>
      productId * 100 + daysOffset;
}

