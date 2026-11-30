import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alisto_app/screens/support_thread_screens.dart';
import 'package:alisto_app/services/support_threads.dart';

// History > System: the conversations with the ALISTO team, read only.
void main() {
  const me = 'uid-me';
  Map<String, dynamic> data({
    String type = 'report',
    String status = 'open',
    String lastSender = 'admins',
    Object? unread = const {'uid-me': 1, 'admins': 0},
  }) => {
    'thread_no': 'TCK-316695',
    'type': type,
    'subject': 'App Issue: App crashes or freezes',
    'status': status,
    'last_message_preview': 'We are looking into it.',
    'last_sender_id': lastSender,
    'last_message_at': Timestamp.fromDate(DateTime(2026, 11, 29, 23, 32)),
    'unread': unread,
  };

  test('a reply from the team that was not read yet is flagged', () {
    final t = SupportThread.fromMap('t1', data(), me);
    expect(t.ticketNo, 'TCK-316695');
    expect(t.typeLabel, 'Problem report');
    expect(t.hasNewReply, isTrue);
    expect(t.isResolved, isFalse);
  });

  test('no "new reply" for my own message or once it is read', () {
    expect(
      SupportThread.fromMap('t', data(lastSender: me), me).hasNewReply,
      isFalse,
    );
    expect(
      SupportThread.fromMap(
        't',
        data(unread: const {'uid-me': 0, 'admins': 0}),
        me,
      ).hasNewReply,
      isFalse,
    );
    expect(
      SupportThread.fromMap('t', data(unread: null), me).hasNewReply,
      isFalse,
    );
  });

  test('types have readable names and a resolved status is recognised', () {
    expect(
      SupportThread.fromMap('t', data(type: 'support'), me).typeLabel,
      'Support request',
    );
    expect(
      SupportThread.fromMap('t', data(type: 'care_plan'), me).typeLabel,
      'Care plan payment',
    );
    expect(
      SupportThread.fromMap('t', data(type: 'direct'), me).typeLabel,
      'Message',
    );
    expect(
      SupportThread.fromMap('t', data(status: 'resolved'), me).isResolved,
      isTrue,
    );
  });

  test('a thread without a subject or time does not break', () {
    final t = SupportThread.fromMap('t', {'type': 'report'}, me);
    expect(t.subject, 'Message');
    expect(t.lastAt, isNotNull);
    expect(t.unreadForMe, 0);
  });

  test('a message is read with its sender and system flag', () {
    final m = SupportMessage.fromMap('m1', {
      'sender_id': 'admins',
      'sender_name': 'ALISTO Support',
      'sender_role': 'admin',
      'body': 'Hello',
      'is_system': false,
      'created_at': Timestamp.fromDate(DateTime(2026, 11, 30, 0, 5)),
    });
    expect(m.senderRole, 'admin');
    expect(m.isSystem, isFalse);
    expect(m.at, DateTime(2026, 11, 30, 0, 5));
  });

  test('times read like "Nov 29, 11:32 PM"', () {
    expect(
      SupportThreads.formatTime(DateTime(2026, 11, 29, 23, 32)),
      'Nov 29, 11:32 PM',
    );
    expect(
      SupportThreads.formatTime(DateTime(2026, 1, 5, 0, 7)),
      'Jan 5, 12:07 AM',
    );
    expect(
      SupportThreads.formatTime(DateTime(2026, 6, 1, 12, 0)),
      'Jun 1, 12:00 PM',
    );
  });

  testWidgets('the card shows the subject, ticket, status and new reply', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(380, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SupportThreadCard(
            thread: SupportThread.fromMap('t1', data(), me),
          ),
        ),
      ),
    );
    expect(find.text('App Issue: App crashes or freezes'), findsOneWidget);
    expect(find.text('Problem report · TCK-316695'), findsOneWidget);
    expect(find.text('We are looking into it.'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('New reply'), findsOneWidget);
    expect(find.text('Nov 29, 11:32 PM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
