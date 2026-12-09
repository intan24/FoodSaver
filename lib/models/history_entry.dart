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

  Map<String, dynamic> toJson() => {
    'item': item.toJson(),
    'status': status.name,
    'date': date.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String?;
    final status = HistoryStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => HistoryStatus.deleted,
    );
    return HistoryEntry(
      item: FoodItem.fromJson(
        (json['item'] as Map<String, dynamic>?) ?? const {},
      ),
      status: status,
      date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
