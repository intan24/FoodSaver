class FoodItem {
  final String name;
  final String location;
  final DateTime expiry;
  final String emoji;

  const FoodItem({
    required this.name,
    required this.location,
    required this.expiry,
    required this.emoji,
  });

  /// Sisa hari dari hari ini sampai tanggal kedaluwarsa.
  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiry.year, expiry.month, expiry.day);
    return exp.difference(today).inDays;
  }

  /// True jika tanggal kedaluwarsa sudah melewati [referenceDate] (default hari ini lokal).
  bool isExpiredOn([DateTime? referenceDate]) {
    final now = (referenceDate ?? DateTime.now()).toLocal();
    final localExpiry = expiry.isUtc ? expiry.toLocal() : expiry;
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(localExpiry.year, localExpiry.month, localExpiry.day);
    return exp.isBefore(today);
  }

  /// True jika tanggal kedaluwarsa sudah melewati hari ini.
  bool get isExpired => isExpiredOn();

  bool get isUrgent => daysLeft <= 3;

  String get daysLabel {
    final d = daysLeft;
    if (d < 0) return 'Expired';
    if (d == 0) return 'Today';
    if (d == 1) return '1 Day Left';
    return '$d Days Left';
  }

  String get expiryLabel {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'Expires ${months[expiry.month - 1]} ${expiry.day}, ${expiry.year}';
  }
}
