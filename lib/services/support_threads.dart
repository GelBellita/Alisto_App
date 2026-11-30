import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// One conversation with the ALISTO team that this account is part of: a
/// problem report, a support request, a care-plan payment, or a direct
/// message. The website writes these in `inbox_thread`; the app shows them
/// READ-ONLY under History > System (replying is done in the website Inbox).
class SupportThread {
  final String id;
  final String ticketNo;
  final String type;
  final String subject;
  final String status;
  final String preview;
  final DateTime? lastAt;
  final String lastSenderId;
  final int unreadForMe;
  final String myUid;

  const SupportThread({
    required this.id,
    required this.ticketNo,
    required this.type,
    required this.subject,
    required this.status,
    required this.preview,
    required this.lastAt,
    required this.lastSenderId,
    required this.unreadForMe,
    required this.myUid,
  });

  /// A reply from the other side that this account has not read yet. The app
  /// cannot mark it read, so it clears once it is read in the website Inbox.
  bool get hasNewReply =>
      lastSenderId.isNotEmpty && lastSenderId != myUid && unreadForMe > 0;

  bool get isResolved => status == 'resolved';

  String get typeLabel => switch (type) {
    'report' => 'Problem report',
    'support' => 'Support request',
    'care_plan' => 'Care plan payment',
    'direct' => 'Message',
    _ => 'Message',
  };

  factory SupportThread.fromMap(
    String id,
    Map<String, dynamic> data,
    String myUid,
  ) {
    final unread = data['unread'];
    final mine = unread is Map ? unread[myUid] : null;
    final ts = data['last_message_at'] ?? data['created_at'];
    return SupportThread(
      id: id,
      ticketNo: (data['thread_no'] as String?) ?? '',
      type: (data['type'] as String?) ?? '',
      subject: (data['subject'] as String?)?.trim().isNotEmpty == true
          ? data['subject'] as String
          : 'Message',
      status: (data['status'] as String?) ?? 'open',
      preview: (data['last_message_preview'] as String?) ?? '',
      // A just-written thread has no server time yet: treat it as "now".
      lastAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      lastSenderId: (data['last_sender_id'] as String?) ?? '',
      unreadForMe: mine is num ? mine.toInt() : 0,
      myUid: myUid,
    );
  }
}

/// One message inside a [SupportThread].
class SupportMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String body;
  final bool isSystem;
  final DateTime? at;

  const SupportMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.body,
    required this.isSystem,
    required this.at,
  });

  factory SupportMessage.fromMap(String id, Map<String, dynamic> data) {
    final ts = data['created_at'];
    return SupportMessage(
      id: id,
      senderId: (data['sender_id'] as String?) ?? '',
      senderName: (data['sender_name'] as String?) ?? '',
      senderRole: (data['sender_role'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      isSystem: data['is_system'] == true,
      at: ts is Timestamp ? ts.toDate() : null,
    );
  }
}

class SupportThreads {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// "Nov 29, 11:32 PM".
  static String formatTime(DateTime t) {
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
    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final ampm = t.hour >= 12 ? 'PM' : 'AM';
    return '${months[t.month - 1]} ${t.day}, $hour12:$minute $ampm';
  }

  /// Newest first. Sorted here (not by Firestore) so the query needs no
  /// composite index.
  static Stream<List<SupportThread>> threadsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(const <SupportThread>[]);
    return _db
        .collection('inbox_thread')
        .where('participant_ids', arrayContains: uid)
        .snapshots()
        .map((snap) {
          final list = [
            for (final d in snap.docs)
              SupportThread.fromMap(d.id, d.data(), uid),
          ];
          list.sort(
            (a, b) => (b.lastAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(a.lastAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
          );
          return list;
        });
  }

  /// Oldest first.
  static Stream<List<SupportMessage>> messagesStream(String threadId) {
    return _db
        .collection('inbox_thread')
        .doc(threadId)
        .collection('messages')
        .orderBy('created_at')
        .snapshots()
        .map(
          (snap) => [
            for (final d in snap.docs) SupportMessage.fromMap(d.id, d.data()),
          ],
        );
  }
}
