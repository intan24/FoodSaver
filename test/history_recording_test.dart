import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/models/history_entry.dart';
import 'package:flutter_application_1/screens/dashboard_page.dart';

void main() {
  group('HistoryEntry & FoodItem expiry', () {
    test('HistoryEntry menyimpan item, status, dan tanggal aksi', () {
      final item = FoodItem(
        name: 'Yogurt',
        location: 'Shared Fridge',
        expiry: DateTime(2026, 12, 10),
        emoji: '🥛',
      );
      final actionDate = DateTime(2026, 12, 7, 15, 30);

      final entry = HistoryEntry(
        item: item,
        status: HistoryStatus.used,
        date: actionDate,
      );

      expect(entry.item, same(item));
      expect(entry.status, HistoryStatus.used);
      expect(entry.date, actionDate);
      expect(
        HistoryStatus.values,
        containsAll([
          HistoryStatus.used,
          HistoryStatus.deleted,
          HistoryStatus.expired,
        ]),
      );
    });

    test('isExpiredOn tidak menganggap expired di hari yang sama meski jam berbeda', () {
      final todayMorning = DateTime(2026, 12, 7, 0, 0);
      final todayNight = DateTime(2026, 12, 7, 23, 59);
      final yesterdayNight = DateTime(2026, 12, 6, 23, 59);
      final tomorrowMorning = DateTime(2026, 12, 8, 0, 1);

      final itemMorning = FoodItem(
        name: 'Bread',
        location: 'Room Cabinet',
        expiry: todayMorning,
        emoji: '🍞',
      );
      final itemYesterday = FoodItem(
        name: 'Milk',
        location: 'Shared Fridge',
        expiry: yesterdayNight,
        emoji: '🥛',
      );
      final itemTomorrow = FoodItem(
        name: 'Noodles',
        location: 'Desk',
        expiry: tomorrowMorning,
        emoji: '🍜',
      );

      expect(itemMorning.isExpiredOn(todayNight), isFalse);
      expect(itemYesterday.isExpiredOn(DateTime(2026, 12, 7, 0, 1)), isTrue);
      expect(itemTomorrow.isExpiredOn(todayNight), isFalse);
    });
  });

  group('DashboardPage history recording', () {
    testWidgets('mendeteksi item kedaluwarsa saat dibuka tanpa menganggap item hari ini expired', (
      tester,
    ) async {
      final now = DateTime.now();
      final todayMidnight = DateTime(now.year, now.month, now.day);
      final yesterday = todayMidnight.subtract(const Duration(days: 1));
      final tomorrow = todayMidnight.add(const Duration(days: 1));

      final expiredItem = FoodItem(
        name: 'Old Milk',
        location: 'Shared Fridge',
        expiry: yesterday,
        emoji: '🥛',
      );
      final sameDayItem = FoodItem(
        name: 'Today Bread',
        location: 'Room Cabinet',
        expiry: todayMidnight,
        emoji: '🍞',
      );
      final freshItem = FoodItem(
        name: 'Fresh Apple',
        location: 'Desk',
        expiry: tomorrow,
        emoji: '🍎',
      );

      final recorded = <HistoryEntry>[];

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Intan',
            initialItems: [expiredItem, sameDayItem, freshItem],
            onHistoryAdded: recorded.add,
          ),
        ),
      );

      expect(find.text('Old Milk'), findsNothing);
      expect(find.text('Today Bread'), findsOneWidget);
      expect(find.text('Fresh Apple'), findsOneWidget);

      expect(recorded, hasLength(1));
      expect(recorded.first.item.name, 'Old Milk');
      expect(recorded.first.status, HistoryStatus.expired);
    });

    testWidgets('mencegah item kedaluwarsa yang sama dicatat berulang kali', (
      tester,
    ) async {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1));

      final expiredFirst = FoodItem(
        name: 'Old Yogurt',
        location: 'Shared Fridge',
        expiry: yesterday,
        emoji: '🥛',
      );
      final expiredDuplicate = FoodItem(
        name: 'Old Yogurt',
        location: 'Shared Fridge',
        expiry: yesterday,
        emoji: '🥛',
      );

      final recorded = <HistoryEntry>[];

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Intan',
            initialItems: [expiredFirst, expiredDuplicate],
            onHistoryAdded: recorded.add,
          ),
        ),
      );

      expect(find.text('Old Yogurt'), findsNothing);
      expect(recorded, hasLength(1));
      expect(recorded.first.status, HistoryStatus.expired);
    });

    testWidgets('mencatat riwayat Used sebelum menghapus item dari daftar aktif', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final milk = FoodItem(
        name: 'Whole milk',
        location: 'Shared Fridge',
        expiry: tomorrow,
        emoji: '🥛',
      );
      final recorded = <HistoryEntry>[];

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Intan',
            initialItems: [milk],
            onHistoryAdded: recorded.add,
          ),
        ),
      );

      await tester.tap(find.text('Whole milk'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Mark as Used'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as Used'));
      await tester.pumpAndSettle();

      expect(find.text('Whole milk'), findsNothing);
      expect(recorded, hasLength(1));
      expect(recorded.first.item.name, 'Whole milk');
      expect(recorded.first.status, HistoryStatus.used);
    });

    testWidgets('mencatat riwayat Deleted sebelum menghapus item dari daftar aktif', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 2));
      final bread = FoodItem(
        name: 'Sliced bread',
        location: 'Room Cabinet',
        expiry: tomorrow,
        emoji: '🍞',
      );
      final recorded = <HistoryEntry>[];

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Intan',
            initialItems: [bread],
            onHistoryAdded: recorded.add,
          ),
        ),
      );

      await tester.tap(find.text('Sliced bread'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Sliced bread'), findsNothing);
      expect(recorded, hasLength(1));
      expect(recorded.first.item.name, 'Sliced bread');
      expect(recorded.first.status, HistoryStatus.deleted);
    });

    testWidgets('alur edit makanan tetap berjalan tanpa mencatat riwayat Used/Deleted', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 3));
      final noodles = FoodItem(
        name: 'Instant noodles',
        location: 'Desk',
        expiry: tomorrow,
        emoji: '🍜',
      );
      final recorded = <HistoryEntry>[];

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Intan',
            initialItems: [noodles],
            onHistoryAdded: recorded.add,
          ),
        ),
      );

      await tester.tap(find.text('Instant noodles'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Edit Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Food'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Spicy noodles');
      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Spicy noodles'), findsOneWidget);
      expect(find.text('Instant noodles'), findsNothing);
      expect(recorded, isEmpty);
    });

    testWidgets(
      'tombol Delete Food menampilkan konfirmasi dan mencatat riwayat Deleted saat dikonfirmasi',
      (tester) async {
        final tomorrow = DateTime.now().add(const Duration(days: 2));
        final yogurt = FoodItem(
          name: 'Greek yogurt',
          location: 'Shared Fridge',
          expiry: tomorrow,
          emoji: '🥛',
        );
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [yogurt],
              onHistoryAdded: recorded.add,
            ),
          ),
        );

        await tester.tap(find.text('Greek yogurt'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Delete Food'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete Food'));
        await tester.pumpAndSettle();

        expect(find.text('Delete this item?'), findsOneWidget);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(find.text('Greek yogurt'), findsNothing);
        expect(recorded, hasLength(1));
        expect(recorded.first.item.name, 'Greek yogurt');
        expect(recorded.first.status, HistoryStatus.deleted);

        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('Greek yogurt'), findsOneWidget);
      },
    );

    testWidgets(
      'membatalkan dialog Delete Food tidak mengubah daftar makanan atau mencatat riwayat',
      (tester) async {
        final tomorrow = DateTime.now().add(const Duration(days: 2));
        final apple = FoodItem(
          name: 'Red apple',
          location: 'Desk',
          expiry: tomorrow,
          emoji: '🍎',
        );
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [apple],
              onHistoryAdded: recorded.add,
            ),
          ),
        );

        await tester.tap(find.text('Red apple'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Delete Food'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete Food'));
        await tester.pumpAndSettle();

        expect(find.text('Delete this item?'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(find.text('Delete this item?'), findsNothing);
        expect(find.text('Food Details'), findsOneWidget);
        expect(recorded, isEmpty);

        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        expect(find.text('Red apple'), findsOneWidget);
        expect(recorded, isEmpty);
      },
    );
  });
}
