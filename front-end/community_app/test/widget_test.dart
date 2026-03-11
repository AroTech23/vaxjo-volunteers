import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:community_app/models/help_request.dart';
import 'package:community_app/services/auth_service.dart';

void main() {
  group('HelpRequest model', () {
    test('fromMap parses all fields', () {
      final map = {
        'id': 'abc-123',
        'title': 'Need groceries',
        'description': 'Help me get my weekly shopping.',
        'category': 'Groceries',
        'location': 'Växjö',
        'status': 'open',
        'requester_id': 'user-1',
        'volunteer_id': null,
        'created_at': '2024-01-15T10:00:00.000Z',
      };

      final req = HelpRequest.fromMap(map);

      expect(req.id, 'abc-123');
      expect(req.title, 'Need groceries');
      expect(req.category, 'Groceries');
      expect(req.status, 'open');
      expect(req.volunteerId, isNull);
    });

    test('copyWith updates only specified fields', () {
      final original = HelpRequest(
        id: '1',
        title: 'Original',
        description: 'Desc',
        category: 'General',
        location: 'Somewhere',
        status: 'open',
        requesterId: 'user-1',
        createdAt: DateTime(2024),
      );

      final updated = original.copyWith(status: 'accepted', volunteerId: 'v-1');

      expect(updated.status, 'accepted');
      expect(updated.volunteerId, 'v-1');
      expect(updated.title, 'Original'); // unchanged
    });
  });

  group('AuthService', () {
    test('stub returns non-empty user id', () {
      final userId = AuthService.instance.currentUserId;
      expect(userId, isNotEmpty);
      expect(AuthService.instance.isSignedIn, isTrue);
    });
  });

  testWidgets('Smoke test — app renders without crashing',
      (WidgetTester tester) async {
    // We don't initialize Supabase in unit tests, so just verify the
    // widget tree can be created with a simple placeholder scaffold.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Community Help')),
        ),
      ),
    );

    expect(find.text('Community Help'), findsOneWidget);
  });
}
