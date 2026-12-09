import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/repositories/food_repository.dart';
import 'package:flutter_application_1/screens/settings_page.dart';
import 'package:flutter_application_1/services/notification_service.dart';

void main() {
  test('Deterministic notification IDs use foodId * 10 + 2 / + 1', () {
    expect(NotificationService.reminderIdH2(1), 12);
    expect(NotificationService.reminderIdH1(1), 11);
    expect(NotificationService.reminderIdH2(42), 422);
    expect(NotificationService.reminderIdH1(42), 421);
  });

  test('NotificationService & FoodRepository handle past and future expiry safely', () async {
    await NotificationService.instance.init();

    final now = DateTime.now();
    final tomorrowItem = FoodItem(
      name: 'Susu UHT',
      location: 'Shared Fridge',
      expiry: now.add(const Duration(days: 1)),
      emoji: '🥛',
    );
    final futureItem = FoodItem(
      name: 'Roti Tawar',
      location: 'Room Cabinet',
      expiry: now.add(const Duration(days: 5)),
      emoji: '🍞',
    );

    final addTomorrow = await FoodRepository.instance.addItem(tomorrowItem);
    expect(addTomorrow.item.id, isNotNull);

    final addFuture = await FoodRepository.instance.addItem(futureItem);
    expect(addFuture.item.id, isNotNull);
    expect(addFuture.item.id, isNot(addTomorrow.item.id));

    final updated = await FoodRepository.instance.updateItem(
      addFuture.item,
      addFuture.item.copyWith(expiry: now.add(const Duration(days: 6))),
    );
    expect(updated.id, addFuture.item.id);

    await FoodRepository.instance.removeItem(updated);
    await FoodRepository.instance.rescheduleAll([addTomorrow.item]);
  });

  testWidgets('SettingsPage shows debug test notification button in debug mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SettingsPage(
            userName: 'Anggun',
            totalItems: 2,
            expiringSoonItems: 1,
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Test Notification (Debug)'));
    expect(find.text('Test Notification (Debug)'), findsOneWidget);

    await tester.tap(find.text('Test Notification (Debug)'));
    await tester.pumpAndSettle();

    expect(
      find.text('Notifikasi uji dijadwalkan untuk 1 menit dari sekarang.'),
      findsOneWidget,
    );
  });
}
