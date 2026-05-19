import 'dart:typed_data';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

import '../models/reminder_model.dart';
import '../core/constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId    = AppConstants.reminderChannelId;
  static const String _channelName  = AppConstants.reminderChannelName;

  // ── Init ─────────────────────────────────────────────────────────────────
  Future<void> init() async {
    // 1. Load all IANA timezone definitions
    tz_data.initializeTimeZones();

    // 2. ⚠️ CRITICAL: read the device's REAL timezone (e.g. "Asia/Kolkata")
    //    Without this, tz.local defaults to UTC and all scheduled times
    //    will be off by the UTC offset (e.g. 10:50 PM IST fires at 4:20 AM IST).
    final String deviceTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(deviceTimeZone));

    // 3. Android & iOS init settings
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: _onBgResponse,
    );

    // 4. Create the Android notification channel with ALARM audio routing
    //    Alarm routing: plays through alarm volume, bypasses Silent/DnD mode
    const alarmChannel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'H2O Tracker hydration reminders',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
      // audioAttributesUsage is set per-notification on AndroidNotificationDetails
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(alarmChannel);
  }

  // ── Notification tap handlers ─────────────────────────────────────────────
  static void _onResponse(NotificationResponse r) {
    // 'drink_now' → showsUserInterface: true brings the app forward
  }

  @pragma('vm:entry-point')
  static void _onBgResponse(NotificationResponse r) {}

  // ── Request permission (Android 13+) ─────────────────────────────────────
  Future<bool> requestPermission() async {
    final android = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    return android ?? true;
  }

  // ── Schedule a daily recurring reminder ──────────────────────────────────
  Future<void> scheduleReminder(ReminderModel reminder) async {
    if (!reminder.isEnabled) {
      await cancelReminder(reminder.id);
      return;
    }

    // Use tz.local which is now correctly set to the device's timezone
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final id = reminder.id.hashCode.abs() % 100000;

    await _plugin.zonedSchedule(
      id,
      '💧 Time to Hydrate!',
      reminder.label,
      scheduled,
      _alarmDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repeats daily
    );
  }

  // ── Alarm-style notification details ────────────────────────────────────
  NotificationDetails _alarmDetails() {
    // Long repeating vibration: on 800ms, off 200ms × 5 times ≈ 5 seconds
    final vibration = Int64List.fromList([
      0,
      800, 200,
      800, 200,
      800, 200,
      800, 200,
      800,
    ]);

    final android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'H2O Tracker hydration reminders',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      vibrationPattern: vibration,
      // ── Alarm-style behavior ──────────────────────────────────────────
      // Routes through alarm audio stream → plays even on silent mode
      audioAttributesUsage: AudioAttributesUsage.alarm,
      // Shows as full-screen overlay when phone is locked/idle
      fullScreenIntent: true,
      // Auto-cancel when user taps — action buttons handle explicit dismiss
      autoCancel: false,
      ongoing: false,
      color: const Color(0xFF00BCD4),
      icon: '@mipmap/ic_launcher',
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      // ── Action buttons ────────────────────────────────────────────────
      actions: const [
        AndroidNotificationAction(
          'drink_now',
          '💧 Drink Now',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          'dismiss',
          'Cancel',
          cancelNotification: true,
        ),
      ],
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    return NotificationDetails(android: android, iOS: ios);
  }

  // ── Immediate test notification ───────────────────────────────────────────
  Future<void> showTestNotification() async {
    await _plugin.show(
      99999,
      '💧 H2O Tracker Test',
      'Notification is working! Alarm channel active 🌊',
      _alarmDetails(),
    );
  }

  Future<void> cancelReminder(String id) async {
    await _plugin.cancel(id.hashCode.abs() % 100000);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
