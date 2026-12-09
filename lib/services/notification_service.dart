import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/food_item.dart';

/// Satu-satunya class yang berinteraksi langsung dengan plugin
/// `flutter_local_notifications` dan inisialisasi zona waktu lokal.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'expiry_reminders';
  static const String _channelName = 'Pengingat Kedaluwarsa';
  static const String _channelDescription =
      'Notifikasi pengingat bahan makanan yang akan segera kedaluwarsa';
  static const int _debugNotificationId = 999999;
  static const int reminderHour = 8;
  static const int reminderMinute = 0;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static int reminderIdH2(int foodId) => foodId * 10 + 2;
  static int reminderIdH1(int foodId) => foodId * 10 + 1;

  /// Menginisialisasi zona waktu lokal perangkat dan plugin notifikasi.
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    await _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: settings);
      await _createAndroidChannel();
    } catch (_) {
      // Diabaikan pada lingkungan unit/widget test tanpa platform plugin.
    }

    _initialized = true;
  }

  Future<void> _configureLocalTimezone() async {
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    } catch (_) {
      // Fallback aman bila platform channel atau nama zona waktu tidak tersedia.
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> _createAndroidChannel() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
    );
    await androidPlugin.createNotificationChannel(channel);
  }

  /// Meminta izin notifikasi dari pengguna.
  /// Mengembalikan `true` jika diizinkan, `false` jika ditolak.
  Future<bool> requestPermission() async {
    await init();

    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        final alreadyEnabled = await androidPlugin.areNotificationsEnabled();
        if (alreadyEnabled == true) {
          return true;
        }
        final granted = await androidPlugin.requestNotificationsPermission();
        return granted ?? false;
      }

      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (iosPlugin != null) {
        final granted = await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (_) {
      return true;
    }

    return true;
  }

  NotificationDetails _notificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin == null) {
        return AndroidScheduleMode.inexactAllowWhileIdle;
      }
      final canScheduleExact = await androidPlugin
          .canScheduleExactNotifications();
      if (canScheduleExact == true) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
      final exactGranted = await androidPlugin.requestExactAlarmsPermission();
      if (exactGranted == true) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
    } catch (_) {
      // Jatuh ke mode inexact jika izin alarm tepat waktu gagal/tidak tersedia.
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Menjadwalkan pengingat H-2 dan H-1 pukul 08.00 waktu lokal perangkat.
  /// Pengingat yang waktunya sudah lewat akan dilewati.
  Future<void> scheduleExpiryReminders(FoodItem item) async {
    final foodId = item.id;
    if (foodId == null) return;

    await init();

    final now = tz.TZDateTime.now(tz.local);
    final scheduleMode = await _resolveAndroidScheduleMode();
    final details = _notificationDetails();

    final reminders = [
      (
        id: reminderIdH2(foodId),
        daysBefore: 2,
        body: '${item.name} kedaluwarsa dalam 2 hari',
      ),
      (
        id: reminderIdH1(foodId),
        daysBefore: 1,
        body: '${item.name} kedaluwarsa besok',
      ),
    ];

    for (final reminder in reminders) {
      final targetDate = DateTime(
        item.expiry.year,
        item.expiry.month,
        item.expiry.day,
      ).subtract(Duration(days: reminder.daysBefore));

      final scheduledDate = tz.TZDateTime(
        tz.local,
        targetDate.year,
        targetDate.month,
        targetDate.day,
        reminderHour,
        reminderMinute,
      );

      if (!scheduledDate.isAfter(now)) {
        continue;
      }

      await _zonedScheduleWithFallback(
        id: reminder.id,
        title: 'Segera habis!',
        body: reminder.body,
        scheduledDate: scheduledDate,
        details: details,
        preferredMode: scheduleMode,
      );
    }
  }

  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    required AndroidScheduleMode preferredMode,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: preferredMode,
      );
    } on PlatformException {
      if (preferredMode != AndroidScheduleMode.inexactAllowWhileIdle) {
        try {
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (_) {
          // Diabaikan pada lingkungan test.
        }
      }
    } catch (_) {
      // Diabaikan pada lingkungan unit/widget test tanpa platform plugin.
    }
  }

  /// Membatalkan pengingat H-2 dan H-1 untuk suatu bahan berdasarkan [foodId].
  Future<void> cancelReminders(int foodId) async {
    await init();
    try {
      await _plugin.cancel(id: reminderIdH2(foodId));
      await _plugin.cancel(id: reminderIdH1(foodId));
    } catch (_) {
      // Diabaikan pada lingkungan unit/widget test tanpa platform plugin.
    }
  }

  /// Menjadwalkan ulang semua pengingat untuk daftar bahan aktif.
  Future<void> rescheduleAll(List<FoodItem> items) async {
    await init();
    for (final item in items) {
      final foodId = item.id;
      if (foodId == null) continue;
      await cancelReminders(foodId);
      await scheduleExpiryReminders(item);
    }
  }

  /// Khusus mode debug: menjadwalkan notifikasi uji 1 menit dari sekarang.
  Future<bool> scheduleDebugTestNotification() async {
    if (!kDebugMode) return false;

    final granted = await requestPermission();
    if (!granted) return false;

    final scheduledDate = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(minutes: 1));
    final scheduleMode = await _resolveAndroidScheduleMode();

    await _zonedScheduleWithFallback(
      id: _debugNotificationId,
      title: 'Tes Notifikasi FoodSaver',
      body: 'Notifikasi uji kedaluwarsa berhasil dijadwalkan (1 menit).',
      scheduledDate: scheduledDate,
      details: _notificationDetails(),
      preferredMode: scheduleMode,
    );
    return true;
  }
}
