import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/models/user_model.dart';
import 'package:doc_connect_app/features/home/presentation/widgets/doc_connect_header.dart';

void main() {
  group('DocConnectHeader', () {
    testWidgets('renders branding, avatar and action icons', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: DocConnectHeader(
              currentUser: UserModel(firstName: 'Mohd Arsad', lastName: 'Ali'),
              unreadNotifications: 3,
              unreadMessages: 5,
            ),
          ),
        ),
      );

      // Verify branding
      expect(find.text('DocConnect '), findsOneWidget);
      expect(find.text('Pro'), findsOneWidget);
      expect(find.text('Doctors Network'), findsOneWidget);

      // Verify badges with real counts
      expect(find.text('3'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      // Verify action icons
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
    });

    testWidgets(
      'hides notification and message badges when unread count is 0',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              appBar: DocConnectHeader(
                currentUser: UserModel(firstName: 'Sarah', lastName: 'Connor'),
                unreadNotifications: 0,
                unreadMessages: 0,
              ),
            ),
          ),
        );

        expect(find.text('0'), findsNothing);
      },
    );

    testWidgets('triggers callbacks when buttons are tapped', (tester) async {
      bool avatarTapped = false;
      bool searchTapped = false;
      bool notifsTapped = false;
      bool messagesTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: DocConnectHeader(
              currentUser: const UserModel(firstName: 'John'),
              unreadNotifications: 1,
              unreadMessages: 1,
              onAvatarTap: () => avatarTapped = true,
              onSearchTap: () => searchTapped = true,
              onNotificationsTap: () => notifsTapped = true,
              onMessagesTap: () => messagesTapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.search_rounded));
      expect(searchTapped, isTrue);

      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      expect(notifsTapped, isTrue);

      await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
      expect(messagesTapped, isTrue);

      await tester.tap(find.text('J'));
      expect(avatarTapped, isTrue);
    });
  });
}
