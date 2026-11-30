import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// One choice in the "Report a Problem" form. Same categories and wording as
/// the website's Help & Support page, so an admin sees the same thing from both.
class ReportCategory {
  final String key;
  final String label;

  /// sub-key -> label. Empty for "Other" (no second question).
  final Map<String, String> subs;
  const ReportCategory(this.key, this.label, this.subs);
}

/// Sends a "Report a Problem" to the ALISTO team.
///
/// It becomes an `inbox_thread` of type `report` with its first message, the
/// same shape the website makes (inbox_service.create_thread), so it shows up
/// in the admin's Inbox / Support list and replies reach the sender's Inbox on
/// the website. Same pattern the app already uses for a care-plan payment
/// (care_plan_service.dart); the matching rule is in firestore.rules.
class SupportService {
  static const List<ReportCategory> reportCategories = [
    ReportCategory('app', 'App Issue', {
      'crash': 'App crashes or freezes',
      'buttons': 'Buttons or links not working',
      'slow': 'App is slow',
      'other_app': 'Other app issue',
    }),
    ReportCategory('device', 'Device Issue', {
      'connect': "Device won't connect",
      'battery': 'Battery drains too fast',
      'voice': "Device isn't detecting voice",
      'other_device': 'Other device issue',
    }),
    ReportCategory('alert', 'Alert Issue', {
      'not_received': "Alert wasn't received",
      'false_alarm': 'False alarm triggered',
      'wrong_location': 'Location was incorrect',
      'other_alert': 'Other alert issue',
    }),
    ReportCategory('account', 'Account Issue', {
      'login': "Can't log in",
      'reset_password': "Can't reset password",
      'profile_info': 'Profile info is wrong',
      'other_account': 'Other account issue',
    }),
    ReportCategory('other', 'Other', {}),
  ];

  static const int descriptionMin = 5;
  static const int descriptionMax = 2000;
  static const int maxPerWindow = 5;
  static const Duration window = Duration(minutes: 10);
  static const Duration _serverWait = Duration(seconds: 15);

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final List<DateTime> _recent = [];

  static ReportCategory? categoryByKey(String? key) {
    for (final c in reportCategories) {
      if (c.key == key) return c;
    }
    return null;
  }

  /// Why the form cannot be sent yet, or null when it is fine. Same checks as
  /// the website's /help-support/report.
  static String? validate({
    required ReportCategory? category,
    required String? subKey,
    required String description,
    required String replyEmail,
  }) {
    if (category == null) return 'Please choose a category.';
    if (category.subs.isNotEmpty && !category.subs.containsKey(subKey)) {
      return 'Please choose what best describes the problem.';
    }
    final text = description.trim();
    if (text.length < descriptionMin) return 'Please describe the problem.';
    if (text.length > descriptionMax) {
      return 'Please keep the description under $descriptionMax characters.';
    }
    final email = replyEmail.trim();
    if (email.isNotEmpty && !_emailPattern.hasMatch(email)) {
      return 'Please enter a valid email or leave it blank.';
    }
    return null;
  }

  /// "Device Issue: Battery drains too fast" (just the category for "Other").
  static String subjectFor(ReportCategory category, String? subKey) {
    final sub = category.subs[subKey];
    return sub == null || sub.isEmpty
        ? category.label
        : '${category.label}: $sub';
  }

  /// "TCK-ABC123", made from the end of the thread id like the website does.
  static String ticketNoFor(String threadId) {
    final tail = threadId.length > 6
        ? threadId.substring(threadId.length - 6)
        : threadId;
    return 'TCK-${tail.toUpperCase()}';
  }

  /// Too many reports just now (the website allows 5 in 10 minutes).
  static bool tooManyRecent([DateTime? now]) {
    final t = now ?? DateTime.now();
    _recent.removeWhere((d) => t.difference(d) > window);
    return _recent.length >= maxPerWindow;
  }

  /// A new id for one report. Keep it for retries of the SAME report: sending
  /// it again with the same id replaces it instead of making a duplicate.
  static String newThreadId() {
    var uid = 'anon';
    try {
      uid = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    } catch (_) {
      // Firebase is not started (for example in a widget test).
    }
    final prefix = uid.length > 6 ? uid.substring(0, 6) : uid;
    return 'rpt_${prefix}_${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Sends the report and returns its ticket number. Throws on failure.
  static Future<String> submitProblemReport({
    required String threadId,
    required ReportCategory category,
    required String? subKey,
    required String description,
    required String replyEmail,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in again.');
    final uid = user.uid;
    final db = FirebaseFirestore.instance;

    var name = user.displayName ?? '';
    var role = 'family';
    try {
      final profile = await db
          .collection('user_account')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 6));
      final data = profile.data() ?? {};
      name = (data['full_name'] as String?)?.trim().isNotEmpty == true
          ? data['full_name'] as String
          : name;
      role = (data['role'] as String?)?.isNotEmpty == true
          ? data['role'] as String
          : role;
    } catch (_) {
      // The report is still worth sending with a plain name.
    }
    if (name.isEmpty) name = 'User';

    final body = description.trim();
    final preview = body.length > 90 ? '${body.substring(0, 90)}…' : body;
    final subKeyUsed = category.subs.isEmpty ? null : subKey;
    final email = replyEmail.trim().toLowerCase();
    final meta = <String, dynamic>{
      'category': category.key,
      'category_label': category.label,
      if (subKeyUsed != null) 'subcategory': subKeyUsed,
      if (subKeyUsed != null) 'subcategory_label': category.subs[subKeyUsed],
      if (email.isNotEmpty) 'reply_email': email,
    };

    final thread = db.collection('inbox_thread').doc(threadId);
    final batch = db.batch();
    batch.set(thread, {
      'thread_no': ticketNoFor(threadId),
      'type': 'report',
      'subject': subjectFor(category, subKeyUsed),
      'status': 'open',
      'participant_ids': [uid, 'admins'],
      'participants': {
        uid: {'name': name, 'role': role},
        'admins': {'name': 'ALISTO Support', 'role': 'admin'},
      },
      'unread': {uid: 0, 'admins': 1},
      'created_by': uid,
      'elder_id': '',
      'elder_name': '',
      'related_id': '',
      'meta': meta,
      'last_message_at': FieldValue.serverTimestamp(),
      'last_message_preview': preview,
      'last_sender_id': uid,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    batch.set(thread.collection('messages').doc(), {
      'sender_id': uid,
      'sender_key': uid,
      'sender_name': name,
      'sender_role': role,
      'body': body,
      'is_system': false,
      'created_at': FieldValue.serverTimestamp(),
    });
    await batch.commit().timeout(_serverWait);
    _recent.add(DateTime.now());
    return ticketNoFor(threadId);
  }
}
