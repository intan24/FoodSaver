import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/models/history_entry.dart';
import 'package:flutter_application_1/screens/dashboard_page.dart';

void main() {
  group('Expired bug regression tests', () {
    testWidgets(
      'Dashboard mulai dengan item kedaluwarsa mencatat HistoryStatus.expired dan tampil di Stats',
      (tester) async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final pastDate = today.subtract(const Duration(days: 6));

        final expiredBayam = FoodItem(
          name: 'Bayam',
          location: 'Shared Fridge',
          expiry: pastDate,
          emoji: '🥦',
        );
        final todayMilk = FoodItem(
          name: 'Susu Hari Ini',
          location: 'Shared Fridge',
          expiry: today,
          emoji: '🥛',
        );
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [expiredBayam, todayMilk],
              onHistoryAdded: recorded.add,
            ),
          ),
        );

        // Bayam kedaluwarsa dikeluarkan dari Home, Susu Hari Ini tetap aktif.
        expect(find.text('Bayam'), findsNothing);
        expect(find.text('Susu Hari Ini'), findsOneWidget);

        // Tercatat sebagai Expired (bukan Used/Deleted).
        expect(recorded, hasLength(1));
        expect(recorded.first.item.name, 'Bayam');
        expect(recorded.first.status, HistoryStatus.expired);

        // Muncul di tab Stats dengan Expired = 1 dan tidak menampilkan empty state.
        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();

        expect(find.text('No food history yet'), findsNothing);
        expect(find.text('Bayam'), findsOneWidget);
        expect(find.text('1 item'), findsOneWidget);
      },
    );

    testWidgets(
      'menambahkan makanan dengan tanggal kedaluwarsa lampau mencatat Expired dan muncul di Stats',
      (tester) async {
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: const [],
              onHistoryAdded: recorded.add,
            ),
          ),
        );

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Bayam');

        // Pilih tanggal di 2 bulan sebelumnya agar pasti sudah melewati tanggal lokal hari ini.
        await tester.ensureVisible(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Save Food'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Food'));
        await tester.pumpAndSettle();

        // Bayam langsung terdeteksi expired, dikeluarkan dari Home, dan masuk ke Stats.
        expect(find.text('Bayam'), findsNothing);
        expect(recorded, hasLength(1));
        expect(recorded.first.item.name, 'Bayam');
        expect(recorded.first.status, HistoryStatus.expired);

        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('Bayam'), findsOneWidget);
        expect(find.text('No food history yet'), findsNothing);
      },
    );

    testWidgets(
      'mengedit makanan menjadi tanggal kedaluwarsa lampau mencatat Expired dan muncul di Stats',
      (tester) async {
        final tomorrow = DateTime.now().add(const Duration(days: 2));
        final bayam = FoodItem(
          name: 'Bayam',
          location: 'Shared Fridge',
          expiry: tomorrow,
          emoji: '🥦',
        );
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [bayam],
              onHistoryAdded: recorded.add,
            ),
          ),
        );

        await tester.tap(find.text('Bayam'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Edit Food'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit Food'));
        await tester.pumpAndSettle();

        // Ubah tanggal menjadi sudah lewat.
        await tester.ensureVisible(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Save'));
        await tester.pumpAndSettle();

        // Bayam yang sekarang expired dicatat sebagai Expired dan dikeluarkan dari Home.
        expect(find.text('Bayam'), findsNothing);
        expect(recorded, hasLength(1));
        expect(recorded.first.item.name, 'Bayam');
        expect(recorded.first.status, HistoryStatus.expired);

        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('Bayam'), findsOneWidget);
      },
    );

    testWidgets(
      'saat aplikasi kembali aktif (resumed) di hari berikutnya, item kedaluwarsa dicatat Expired sekali saja',
      (tester) async {
        DateTime fakeNow = DateTime(2026, 12, 1, 10, 0);
        final bayam = FoodItem(
          name: 'Bayam',
          location: 'Shared Fridge',
          expiry: DateTime(2026, 12, 1),
          emoji: '🥦',
        );
        final recorded = <HistoryEntry>[];

        await tester.pumpWidget(
          MaterialApp(
            home: DashboardPage(
              userName: 'Intan',
              initialItems: [bayam],
              onHistoryAdded: recorded.add,
              nowProvider: () => fakeNow,
            ),
          ),
        );

        // Pada Dec 1, Bayam belum expired -> masih di Home, riwayat masih kosong.
        expect(find.text('Bayam'), findsOneWidget);
        expect(recorded, isEmpty);

        // Masih di Dec 1 malam (beda jam di hari yang sama) -> resumed tidak menganggap expired.
        fakeNow = DateTime(2026, 12, 1, 23, 59);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.text('Bayam'), findsOneWidget);
        expect(recorded, isEmpty);

        // Hari berganti ke Dec 2 dan aplikasi resumed -> Bayam dicatat Expired sekali.
        fakeNow = DateTime(2026, 12, 2, 7, 0);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();

        expect(find.text('Bayam'), findsNothing);
        expect(recorded, hasLength(1));
        expect(recorded.first.status, HistoryStatus.expired);

        // Resumed ulang tidak mencatat ganda.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(recorded, hasLength(1));

        await tester.tap(find.text('Stats'));
        await tester.pumpAndSettle();
        expect(find.text('Bayam'), findsOneWidget);
        expect(find.text('1 item'), findsOneWidget);
      },
    );
  });
}
