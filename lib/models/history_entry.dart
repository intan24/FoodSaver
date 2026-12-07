import 'package:flutter_application_1/models/food_item.dart';

/// Status aksi akhir item makanan yang masuk ke riwayat.
enum HistoryStatus {
  used,
  deleted,
  expired,
}

/// Catatan riwayat untuk item makanan yang sudah digunakan, dihapus, atau kedaluwarsa.
class HistoryEntry {
  final FoodItem item;
  final HistoryStatus status;
  final DateTime date;

  const HistoryEntry({
    required this.item,
    required this.status,
    required this.date,
  });
}
