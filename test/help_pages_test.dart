import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alisto_app/screens/help_pages.dart';

// The three pages behind Help & Support > Other Ways to Get Help.
void main() {
  Widget host(Widget child) => MaterialApp(home: child);

  testWidgets('User Guide shows every step without overflowing', (t) async {
    await t.binding.setSurfaceSize(const Size(380, 2600));
    await t.pumpWidget(host(const UserGuideScreen()));
    expect(find.text('How to use ALISTO'), findsOneWidget);
    expect(find.text('Ask for help'), findsOneWidget);
    expect(find.text('5 seconds to cancel'), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pumpAndSettle();
    expect(find.text('Medicine reminders'), findsOneWidget);
    expect(find.text('Change the device\'s WiFi'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('About ALISTO shows the version, features and team', (t) async {
    await t.binding.setSurfaceSize(const Size(380, 2600));
    await t.pumpWidget(host(const AboutAlistoScreen()));
    expect(find.text('Version $kAppVersion'), findsOneWidget);
    expect(find.text('What is ALISTO?'), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, -4000));
    await t.pumpAndSettle();
    expect(find.text('Development team'), findsOneWidget);
    expect(find.text('Lemuel Alonso'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Report a Problem: asks for a category, then the details', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(380, 2600));
    await t.pumpWidget(
      host(const ReportProblemScreen(initialEmail: 'me@example.com')),
    );
    expect(find.text('Device Issue'), findsOneWidget);
    expect(find.text('me@example.com'), findsOneWidget);

    // Sending an empty form says what is missing and sends nothing.
    await t.tap(find.text('Send report'));
    await t.pump();
    expect(find.text('Please choose a category.'), findsOneWidget);

    // The second question appears for a category that has one.
    await t.tap(find.text('Device Issue'));
    await t.pump();
    expect(find.text('What best describes it?'), findsOneWidget);
    expect(find.text('Device isn\'t detecting voice'), findsOneWidget);
    await t.tap(find.text('Send report'));
    await t.pump();
    expect(
      find.text('Please choose what best describes the problem.'),
      findsOneWidget,
    );

    // "Other" has no second question.
    await t.tap(find.text('Other'));
    await t.pump();
    expect(find.text('What best describes it?'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
