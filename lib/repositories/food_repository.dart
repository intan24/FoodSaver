import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/food_item.dart';
import '../models/history_entry.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

/// Satu-satunya layer yang memanggil [NotificationService] untuk operasi CRUD bahan.
class FoodRepository {
  FoodRepository._();

  static final FoodRepository instance = FoodRepository._();

  String get _userScope => AuthService.instance.currentUserEmail ?? 'guest';
  String get _itemsKey => 'foodsaver_items_v1_$_userScope';
  String get _historyKey => 'foodsaver_history_v1_$_userScope';

  final NotificationService _notifications = NotificationService.instance;
  int _nextId = 1;

  Future<({List<FoodItem> items, List<HistoryEntry> history})?> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawItems = prefs.getString(_itemsKey);
      final rawHistory = prefs.getString(_historyKey);
      if (rawItems == null && rawHistory == null) return null;

      final items = <FoodItem>[];
      if (rawItems != null && rawItems.isNotEmpty) {
        final decoded = jsonDecode(rawItems);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map<String, dynamic>>()) {
            items.add(ensureId(FoodItem.fromJson(entry)));
          }
        }
      }

      final history = <HistoryEntry>[];
      if (rawHistory != null && rawHistory.isNotEmpty) {
        final decoded = jsonDecode(rawHistory);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map<String, dynamic>>()) {
            history.add(HistoryEntry.fromJson(entry));
          }
        }
      }

      return (items: items, history: history);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveState(
    List<FoodItem> items,
    List<HistoryEntry> history,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _itemsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _historyKey,
        jsonEncode(history.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Abaikan pada lingkungan test tanpa platform channel.
    }
  }

  FoodItem ensureId(FoodItem item) {
    if (item.id != null) {
      if (item.id! >= _nextId) {
        _nextId = item.id! + 1;
      }
      return item;
    }
    final assigned = item.copyWith(id: _nextId++);
    return assigned;
  }

  Future<bool> requestNotificationPermission() {
    return _notifications.requestPermission();
  }

  /// Menambahkan bahan dan menjadwalkan pengingat jika izin notifikasi diberikan.
  Future<({FoodItem item, bool notificationScheduled})> addItem(
    FoodItem item,
  ) async {
    final savedItem = ensureId(item);
    final granted = await _notifications.requestPermission();
    if (granted) {
      await _notifications.scheduleExpiryReminders(savedItem);
    }
    return (item: savedItem, notificationScheduled: granted);
  }

  /// Memperbarui bahan: batalkan pengingat lama lalu jadwalkan ulang.
  Future<FoodItem> updateItem(FoodItem oldItem, FoodItem newItem) async {
    final oldId = oldItem.id;
    if (oldId != null) {
      await _notifications.cancelReminders(oldId);
    }
    final updatedItem = newItem.id != null
        ? ensureId(newItem)
        : newItem.copyWith(id: oldId ?? _nextId++);
    await _notifications.scheduleExpiryReminders(updatedItem);
    return updatedItem;
  }

  /// Menghapus atau menandai bahan terpakai/kedaluwarsa: batalkan kedua pengingat.
  Future<void> removeItem(FoodItem item) async {
    final foodId = item.id;
    if (foodId == null) return;
    await _notifications.cancelReminders(foodId);
  }

  Future<void> rescheduleAll(List<FoodItem> items) {
    return _notifications.rescheduleAll(items);
  }

  Future<bool> scheduleDebugTestNotification() {
    return _notifications.scheduleDebugTestNotification();
  }
}
