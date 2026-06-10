import 'dart:async';
import 'package:currensee/services/notifictaion_data.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notification =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    // FIX: v19 mein initialize() positional argument leta hai, named 'settings' nahi
    await _notification.initialize(initializationSettings);
  }

  static Future<void> pushNotification({
    required String title,
    required String body,
  }) async {
    try {
      final exchangeRates = await ExchangeRateApiClient.getLatestExchangeRates(
          baseCurrency: 'USD');
      final double usdToPkrRate = exchangeRates['rates']['PKR'];

      const AndroidNotificationDetails androidDetail = AndroidNotificationDetails(
        'important_channel',
        'My Channel',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails notificationDetails =
      NotificationDetails(android: androidDetail);

      // FIX: v19 mein show() positional arguments leta hai — (id, title, body, details)
      await _notification.show(
        100,
        title,
        '$body: $usdToPkrRate PKR',
        notificationDetails,
      );
    } catch (e) {
      debugPrint('Failed to show notification: $e');
    }
  }
}