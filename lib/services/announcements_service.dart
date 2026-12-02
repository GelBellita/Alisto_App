import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'barangays.dart';
import 'loved_ones_service.dart';

/// One announcement posted from the website (admin, or the BHW of the family's
/// barangay). Read-only in the app: it is shown in History > System.
///
/// Firestore `announcement/{id}`: title, body, audience_roles ['family','bhw'],
/// barangay ('' = everyone), created_by_name, created_by_role, created_at.
class Announcement {
  final String id;
  final String title;
  final String body;
  final String barangay; // '' = for everyone
  final String fromName;
  final String fromRole; // 'admin' | 'bhw'
  final DateTime? createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.barangay,
    required this.fromName,
    required this.fromRole,
    required this.createdAt,
  });

  String get fromLabel {
    final role = switch (fromRole) {
      'admin' => 'ALISTO Admin',
      'bhw' => 'Barangay Health Worker',
      _ => '',
    };
    if (fromName.isEmpty) return role.isEmpty ? 'ALISTO' : role;
    return role.isEmpty ? fromName : '$fromName · $role';
  }

  factory Announcement.fromMap(String id, Map<String, dynamic> data) {
    String text(String key) => (data[key] as String?)?.trim() ?? '';
    final ts = data['created_at'];
    return Announcement(
      id: id,
      title: text('title').isEmpty ? 'Announcement' : text('title'),
      body: text('body'),
      barangay: text('barangay'),
      fromName: text('created_by_name'),
      fromRole: text('created_by_role'),
      // Just written (no server time yet): treat as now.
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

/// The barangay an address belongs to, in the website's spelling ('' if none).
String barangayOfAddress(dynamic address) {
  for (final part in addressParts(address)) {
    final name = canonicalBarangay(part);
    if (name != null) return name;
  }
  return '';
}

/// Same rule as the website (barangays.same_barangay): both are known barangays
/// and equal, or the same text. 'Sudlon I' never equals 'Sudlon II'.
bool sameBarangay(String a, String b) {
  final ca = canonicalBarangay(a);
  final cb = canonicalBarangay(b);
  if (ca != null && cb != null) return ca == cb;
  final ka = a.trim().toLowerCase();
  return ka.isNotEmpty && ka == b.trim().toLowerCase();
}

/// An announcement for everyone, or for a barangay one of this family's loved
/// ones lives in.
bool announcementApplies(String barangay, Iterable<String> myBarangays) {
  if (barangay.trim().isEmpty) return true;
  return myBarangays.any((mine) => sameBarangay(mine, barangay));
}

class AnnouncementsService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Live, newest first: a new announcement shows up by itself. Sorted here
  /// (not by Firestore) so the query needs no composite index.
  static Stream<List<Announcement>> stream() {
    return _db
        .collection('announcement')
        .where('audience_roles', arrayContains: 'family')
        .snapshots()
        .asyncMap((snap) async {
          final mine = await _myBarangays();
          final list = [
            for (final d in snap.docs)
              if (announcementApplies(
                ((d.data()['barangay'] as String?) ?? '').trim(),
                mine,
              ))
                Announcement.fromMap(d.id, d.data()),
          ];
          list.sort(
            (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(
                  a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
                ),
          );
          return list;
        })
        .handleError((Object e) {
          // Rules not published yet / offline: the System tab just has none.
          debugPrint('announcements: $e');
        });
  }

  static Future<Set<String>> _myBarangays() async {
    try {
      final lovedOnes = await LovedOnesService.loadLovedOnes();
      return {
        for (final l in lovedOnes)
          if (barangayOfAddress(l.address).isNotEmpty)
            barangayOfAddress(l.address),
      };
    } catch (_) {
      return <String>{};
    }
  }
}
