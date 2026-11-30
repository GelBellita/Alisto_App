import 'package:flutter_test/flutter_test.dart';
import 'package:alisto_app/services/support_service.dart';

// "Report a Problem": the form checks, the subject line and the ticket number
// are the same as the website's, so the admin sees one kind of report.
void main() {
  final device = SupportService.categoryByKey('device')!;
  final other = SupportService.categoryByKey('other')!;
  const okText = 'The device did not hear me at all.';

  test('five categories, and "Other" has no second question', () {
    expect(SupportService.reportCategories.map((c) => c.key), [
      'app',
      'device',
      'alert',
      'account',
      'other',
    ]);
    expect(other.subs, isEmpty);
    expect(device.subs.containsKey('voice'), isTrue);
    expect(SupportService.categoryByKey('nope'), isNull);
  });

  test('a category and what describes it are required', () {
    expect(
      SupportService.validate(
        category: null,
        subKey: null,
        description: okText,
        replyEmail: '',
      ),
      'Please choose a category.',
    );
    expect(
      SupportService.validate(
        category: device,
        subKey: null,
        description: okText,
        replyEmail: '',
      ),
      'Please choose what best describes the problem.',
    );
    expect(
      SupportService.validate(
        category: device,
        subKey: 'x',
        description: okText,
        replyEmail: '',
      ),
      'Please choose what best describes the problem.',
    );
  });

  test('"Other" needs no second choice', () {
    expect(
      SupportService.validate(
        category: other,
        subKey: null,
        description: okText,
        replyEmail: '',
      ),
      isNull,
    );
  });

  test('the description must be 5 to 2000 characters', () {
    String? check(String d) => SupportService.validate(
      category: device,
      subKey: 'voice',
      description: d,
      replyEmail: '',
    );
    expect(check('   hi  '), 'Please describe the problem.');
    expect(check('hello'), isNull);
    expect(check('x' * 2000), isNull);
    expect(check('x' * 2001), contains('under 2000'));
  });

  test('the reply email is optional but must look like an email', () {
    String? check(String e) => SupportService.validate(
      category: device,
      subKey: 'voice',
      description: okText,
      replyEmail: e,
    );
    expect(check(''), isNull);
    expect(check('  '), isNull);
    expect(check('me@example.com'), isNull);
    expect(check('not-an-email'), contains('valid email'));
  });

  test('subject line and ticket number', () {
    expect(
      SupportService.subjectFor(device, 'battery'),
      'Device Issue: Battery drains too fast',
    );
    expect(SupportService.subjectFor(other, null), 'Other');
    expect(
      SupportService.ticketNoFor('rpt_abc123_1700000000000'),
      'TCK-000000',
    );
    expect(SupportService.ticketNoFor('rpt_x_9f8e7d6c5b4a'), 'TCK-6C5B4A');
    expect(SupportService.ticketNoFor('ab'), 'TCK-AB');
  });

  test('no limit is hit before any report was sent', () {
    expect(SupportService.tooManyRecent(), isFalse);
  });
}
