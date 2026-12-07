import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/constants/colors.dart';
import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/models/history_entry.dart';
import 'package:flutter_application_1/screens/dashboard_page.dart';
import 'package:flutter_application_1/screens/stats_page.dart';

void main() {
  group('StatsPage UI', () {
    testWidgets('menampilkan empty state dan ringkasan nol saat riwayat kosong', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatsPage(historyEntries: []),
          ),
        ),
      );

      expect(find.text('Food Stats'), findsOneWidget);
      expect(find.text('No food history yet'), findsOneWidget);
      expect(find.text('0 items'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('Used'), findsNWidgets(2)); // summary card + filter chip
      expect(find.text('Expired'), findsNWidgets(2));
      expect(find.text('Deleted'), findsNWidgets(2));
    });

    testWidgets(
      'mengurutkan riwayat dari terbaru ke terlama, memakai warna status yang tepat, dan menyaring dengan filter chip',
      (tester) async {
        final oldest = HistoryEntry(
          item: FoodItem(
            name: 'Old Milk',
            location: 'Shared Fridge',
            expiry: DateTime(2026, 12, 1),
            emoji: '🥛',
          ),
          status: HistoryStatus.expired,
          date: DateTime(2026, 12, 5, 9, 0),
        );
        final middle = HistoryEntry(
          item: FoodItem(
            name: 'Mystery Snack',
            location: 'Desk',
            expiry: DateTime(2026, 12, 8),
            emoji: '',
          ),
          status: HistoryStatus.deleted,
          date: DateTime(2026, 12, 6, 14, 0),
        );
        final newest = HistoryEntry(
          item: FoodItem(
            name: 'Fresh Bread',
            location: 'Room Cabinet',
            expiry: DateTime(2026, 12, 9),
            emoji: '🍞',
          ),
          status: HistoryStatus.used,
          date: DateTime(2026, 12, 7, 10, 0),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatsPage(historyEntries: [oldest, middle, newest]),
            ),
          ),
        );

        // Urutan terbaru ke terlama.
        final newestY = tester.getTopLeft(find.text('Fresh Bread')).dy;
        final middleY = tester.getTopLeft(find.text('Mystery Snack')).dy;
        final oldestY = tester.getTopLeft(find.text('Old Milk')).dy;
        expect(newestY, lessThan(middleY));
        expect(middleY, lessThan(oldestY));

        // Emoji tampil jika tersedia dan tanggal aksi tampil.
        expect(find.text('🍞'), findsOneWidget);
        expect(find.text('🥛'), findsOneWidget);
        expect(find.text('Dec 7, 2026'), findsOneWidget);

        // Warna teks badge status: Used hijau, Deleted abu-abu, Expired merah.
        final usedBadgeText = tester.widget<Text>(find.text('Used').last);
        final deletedBadgeText = tester.widget<Text>(
          find.text('Deleted').last,
        );
        final expiredBadgeText = tester.widget<Text>(
          find.text('Expired').last,
        );
        expect(usedBadgeText.style?.color, kPrimaryGreen);
        expect(deletedBadgeText.style?.color, const Color(0xFF6B7280));
        expect(expiredBadgeText.style?.color, kDanger);

        // Filter chip Used.
        await tester.tap(find.text('Used').at(1));
        await tester.pumpAndSettle();
        expect(find.text('Fresh Bread'), findsOneWidget);
        expect(find.text('Mystery Snack'), findsNothing);
        expect(find.text('Old Milk'), findsNothing);
        expect(find.text('1 item'), findsOneWidget);

        // Filter chip Deleted.
        await tester.tap(find.text('Deleted').at(1));
        await tester.pumpAndSettle();
        expect(find.text('Mystery Snack'), findsOneWidget);
        expect(find.text('Fresh Bread'), findsNothing);
        expect(find.text('Old Milk'), findsNothing);

        // Filter chip Expired.
        await tester.tap(find.text('Expired').at(1));
        await tester.pumpAndSettle();
        expect(find.text('Old Milk'), findsOneWidget);
        expect(find.text('Fresh Bread'), findsNothing);
        expect(find.text('Mystery Snack'), findsNothing);

        // Filter chip All.
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();
        expect(find.text('3 items'), findsOneWidget);
        expect(find.text('Fresh Bread'), findsOneWidget);
        expect(find.text('Mystery Snack'), findsOneWidget);
        expect(find.text('Old Milk'), findsOneWidget);
      },
    );

    testWidgets('menampilkan pesan kosong saat hasil filter chip tidak ada', (
      tester,
    ) async {
      final onlyUsed = HistoryEntry(
        item: FoodItem(
          name: 'Whole milk',
          location: 'Shared Fridge',
          expiry: DateTime(2026, 12, 10),
          emoji: '🥛',
        ),
        status: HistoryStatus.used,
        date: DateTime(2026, 12, 7),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatsPage(historyEntries: [onlyUsed]),
          ),
        ),
      );

      await tester.tap(find.text('Deleted').at(1));
      await tester.pumpAndSettle();

      expect(find.text('No history items in this filter'), findsOneWidget);
      expect(find.text('0 items'), findsOneWidget);
    });

    testWidgets('tetap rapi tanpa overflow di layar ponsel sempit 320px', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final longItem = HistoryEntry(
        item: FoodItem(
          name: 'Susu Kedelai Organik Rasa Pandan Kemasan Besar',
          location: 'Shared Fridge Compartment Upper Rack',
          expiry: DateTime(2026, 12, 1),
          emoji: '🥛',
        ),
        status: HistoryStatus.expired,
        date: DateTime(2026, 12, 7),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatsPage(historyEntries: [longItem]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Susu Kedelai Organik Rasa Pandan Kemasan Besar'),
        findsOneWidget,
      );
      expect(find.text('Dec 7, 2026'), findsOneWidget);
    });
  });

  group('DashboardPage Stats integration', () {
    testWidgets(
      'berbagi satu sumber data riwayat antar tab Home dan Stats serta mendukung detail dan Add again',
      (tester) async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));
        final tomorrow = today.add(const Duration(days: 1));
        final inTwoDays = today.add(const Duration(days: 2));

        final expiredMilk = FoodItem(
          name: 'Old Milk',
          location: 'Shared Fridge',
          expiry: yesterday,
          emoji: '🥛',
        );
        final activeBread = FoodItem(
          name: 'Sliced Bread',
          location: 'Room Cabinet',
          expiry: tomorrow,
          emoji: '🍞',
        );
        final activeNoodles = FoodItem(
          name: 'Instant Noodles',
          location: 'Desk',
          expiry: inTwoDays,
          emoji: '🍜',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [expiredMilk, activeBread, activeNoodles],
            ),
          ),
        );

        // Pindah ke tab Stats -> 1 expired sudah tercatat, FAB tidak tampil.
        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.text('Old Milk'), findsOneWidget);
        expect(find.text('1 item'), findsOneWidget);

        // Kembali ke Home -> tandai Sliced Bread sebagai Used.
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.byType(FloatingActionButton), findsOneWidget);

        await tester.tap(find.text('Sliced Bread'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Mark as Used'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark as Used'));
        await tester.pumpAndSettle();

        // Hapus Instant Noodles.
        await tester.tap(find.text('Instant Noodles'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        // Pindah ke tab Stats -> riwayat terbaca dari sumber yang sama (1 Used, 1 Expired, 1 Deleted).
        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('3 items'), findsOneWidget);
        expect(find.text('1'), findsNWidgets(3));

        // Pindah ke Home lalu ke Stats lagi -> data tidak di-reset atau diduplikasi.
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('3 items'), findsOneWidget);

        // Ketuk Old Milk -> dialog detail singkat terbuka -> tekan Add again.
        await tester.ensureVisible(find.text('Old Milk'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Old Milk'));
        await tester.pumpAndSettle();

        expect(find.text('Action Date'), findsOneWidget);
        expect(find.text('Storage Location'), findsOneWidget);
        expect(find.text('Expiration Date'), findsOneWidget);
        expect(
          find.text(DateFormat('MMM d, y').format(yesterday)),
          findsOneWidget,
        );

        await tester.tap(find.text('Add again'));
        await tester.pumpAndSettle();

        // AddFoodPage terbuka dengan nama sudah terisi dan tanggal default baru (+7 hari).
        expect(find.text('Add Food'), findsOneWidget);
        final expectedDefaultDate = DateFormat(
          'MMM d, y',
        ).format(today.add(const Duration(days: 7)));
        expect(find.text(expectedDefaultDate), findsOneWidget);

        // Simpan lewat alur AddFoodPage yang sudah ada.
        await tester.tap(find.byTooltip('Save'));
        await tester.pumpAndSettle();

        // Kembali ke tab Home -> Old Milk masuk kembali ke daftar makanan aktif.
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.text('Old Milk'), findsOneWidget);

        // Riwayat di Stats tetap utuh (masih 3 entri, bukan berubah/terhapus).
        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('3 items'), findsOneWidget);
      },
    );
  });
}
