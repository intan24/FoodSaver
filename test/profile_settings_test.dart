import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/screens/dashboard_page.dart';
import 'package:flutter_application_1/screens/login_page.dart';
import 'package:flutter_application_1/screens/profile_page.dart';

void main() {
  List<FoodItem> sampleItems() {
    final now = DateTime.now();
    return [
      FoodItem(
        name: 'Whole milk',
        location: 'Shared Fridge',
        expiry: now.add(const Duration(days: 2)),
        emoji: '🥛',
      ),
      FoodItem(
        name: 'Sliced bread',
        location: 'Room Cabinet',
        expiry: now.add(const Duration(days: 1)),
        emoji: '🍞',
      ),
      FoodItem(
        name: 'Instant noodles',
        location: 'Desk',
        expiry: now.add(const Duration(days: 8)),
        emoji: '🍜',
      ),
    ];
  }

  testWidgets(
    'Dashboard avatar opens ProfilePage and Edit Name updates Dashboard greeting',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Waliya',
            initialItems: sampleItems(),
          ),
        ),
      );

      expect(find.text('Hi, Waliya! 👋'), findsOneWidget);

      await tester.tap(find.byType(CircleAvatar).first);
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Waliya'), findsNWidgets(2));
      expect(find.text('waliya@example.com'), findsNWidgets(2));
      expect(find.text('Total Items'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Expiring Soon'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Shared Fridge'), findsOneWidget);

      await tester.ensureVisible(find.text('Edit Name'));
      await tester.tap(find.text('Edit Name'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Alya');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Alya'), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Hi, Alya! 👋'), findsOneWidget);
    },
  );

  testWidgets(
    'Settings tab renders all sections, hides FAB, supports interactions and logout',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Waliya',
            initialItems: sampleItems(),
          ),
        ),
      );

      expect(find.byType(FloatingActionButton), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(
        find.text('Manage your preferences and notifications.'),
        findsOneWidget,
      );

      // Reminder chips
      expect(find.text('1 Day'), findsOneWidget);
      expect(find.text('2 Days'), findsOneWidget);
      expect(find.text('3 Days'), findsOneWidget);
      await tester.tap(find.text('1 Day'));
      await tester.pumpAndSettle();

      // Switches
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(2));
      await tester.tap(switches.first);
      await tester.tap(switches.last);
      await tester.pumpAndSettle();

      // Storage Locations dialog
      await tester.tap(find.text('Storage Locations'));
      await tester.pumpAndSettle();
      expect(find.text('Shared Fridge'), findsOneWidget);
      expect(find.text('Room Cabinet'), findsOneWidget);
      expect(find.text('Desk'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // View Profile navigation
      await tester.ensureVisible(find.text('View Profile'));
      await tester.tap(find.text('View Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Log Out confirmation -> LoginPage
      await tester.ensureVisible(find.text('Log Out'));
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
    },
  );

  testWidgets(
    'Check button opens Expiring Soon bottom sheet with only urgent items',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardPage(
            userName: 'Anggun',
            initialItems: sampleItems(),
          ),
        ),
      );

      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      expect(find.text('Expiring Soon'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      // Whole milk (2 days) and Sliced bread (1 day) appear both in dashboard and bottom sheet
      expect(find.text('Whole milk'), findsNWidgets(2));
      expect(find.text('Sliced bread'), findsNWidgets(2));
      // Instant noodles (8 days) is not urgent, so it only appears once (in dashboard)
      expect(find.text('Instant noodles'), findsOneWidget);
    },
  );
}
