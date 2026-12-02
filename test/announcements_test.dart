import 'package:flutter_test/flutter_test.dart';
import 'package:alisto_app/services/announcements_service.dart';

void main() {
  group('who an announcement is for', () {
    test('no barangay = everyone', () {
      expect(announcementApplies('', const ['Lahug']), isTrue);
      expect(announcementApplies('  ', const []), isTrue);
    });

    test('a barangay announcement only reaches that barangay', () {
      expect(announcementApplies('Lahug', const ['Lahug']), isTrue);
      expect(announcementApplies('lahug', const ['Lahug']), isTrue);
      expect(announcementApplies('Lahug', const ['Guadalupe']), isFalse);
      expect(announcementApplies('Lahug', const []), isFalse);
    });

    test('Sudlon I and Sudlon II stay different', () {
      expect(sameBarangay('Sudlon I', 'Sudlon II'), isFalse);
      expect(sameBarangay('Sudlon II', 'Sudlon II'), isTrue);
    });
  });

  group('barangay of an address', () {
    test('finds the barangay part of a comma address', () {
      expect(barangayOfAddress('12, Purok 1, Lahug, Cebu City'), 'Lahug');
      expect(barangayOfAddress('nowhere'), '');
      expect(barangayOfAddress(null), '');
    });
  });

  group('announcement parsing', () {
    test('missing fields get safe defaults', () {
      final a = Announcement.fromMap('x', {'body': ' Hello '});
      expect(a.title, 'Announcement');
      expect(a.body, 'Hello');
      expect(a.barangay, '');
      expect(a.fromLabel, 'ALISTO');
    });

    test('sender label', () {
      final admin = Announcement.fromMap('x', {
        'created_by_name': 'Ana',
        'created_by_role': 'admin',
      });
      expect(admin.fromLabel, 'Ana · ALISTO Admin');
      final bhw = Announcement.fromMap('y', {
        'created_by_name': 'Ben',
        'created_by_role': 'bhw',
      });
      expect(bhw.fromLabel, 'Ben · Barangay Health Worker');
    });
  });
}
