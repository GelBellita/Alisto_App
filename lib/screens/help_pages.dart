import 'dart:async';

import 'package:flutter/material.dart';

import '../services/support_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// =========================================================
// The three pages behind "Other Ways to Get Help" (Help & Support):
// User Guide, Report a Problem, About ALISTO.
// =========================================================

/// Shown on the About page. Keep in step with pubspec.yaml's `version`.
const String kAppVersion = '1.0.0';

// ---------------------------------------------------------
// USER GUIDE
// ---------------------------------------------------------
class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  static const List<(String, String)> steps = [
    (
      'Link your loved one\'s device',
      'Register the ALISTO device with its serial number (type it or scan the '
          'QR code). Up to 20 family accounts can be linked to one device, and '
          'each of them sees the same alerts and reminders.',
    ),
    (
      'Add emergency contacts',
      'Add the people who should get the SMS in the emergency contacts '
          'section of the app. They receive the alert on any phone, even '
          'without the app.',
    ),
    (
      'Ask for help',
      'The elderly person says "Alisto" followed by what is wrong, for '
          'example "Alisto, tabang", or presses the SOS button on the device. '
          'ALISTO works without internet.',
    ),
    (
      '5 seconds to cancel',
      'The device speaks a short warning. If it was a mistake, press the '
          'Cancel button on the device within 5 seconds and nothing is sent. '
          'After 5 seconds the alert is already going out.',
    ),
    (
      'The family is alerted',
      'Your contacts get an SMS with the kind of emergency, the location and, '
          'for a spoken alert, the words the device heard. The app also shows '
          'a push notification.',
    ),
    (
      'Respond to the alert',
      'Open the alert in History and tap Respond so the others know someone '
          'is on the way.',
    ),
    (
      'See the history',
      'Every alert is saved in History with its date, time and location. '
          'Share it with a health worker if needed.',
    ),
    (
      'Medicine reminders',
      'Add a medicine and its time in the app. The device says the reminder '
          'out loud at that time, even when the internet is down.',
    ),
    (
      'Change the device\'s WiFi',
      'In Device Information use Change WiFi Network, or Forget WiFi Network '
          'and then connect your phone to "Alisto-Setup" to give it a new '
          'WiFi. Emergency SMS keeps working during this.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('User Guide')),
      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                'How to use ALISTO',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'A short, step-by-step guide.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < steps.length; i++) ...[
                _GuideStep(
                  number: i + 1,
                  title: steps[i].$1,
                  text: steps[i].$2,
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  final int number;
  final String title;
  final String text;
  const _GuideStep({
    required this.number,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// ABOUT ALISTO
// ---------------------------------------------------------
class AboutAlistoScreen extends StatelessWidget {
  const AboutAlistoScreen({super.key});

  static const List<String> features = [
    'Offline voice detection of Cebuano emergency phrases',
    'SOS button and a 5-second false alarm cancel',
    'SMS to emergency contacts with the emergency type and location',
    'Push notifications and alert history in this app',
    'Medicine reminders spoken by the device',
    'Works without internet for detection and SMS',
  ];

  static const List<String> howItWorks = [
    'The device listens for "Alisto" and an emergency phrase.',
    'The speech is analysed on the device itself.',
    'A 5-second cancel timer starts.',
    'If it is not cancelled, the alert is sent by SMS.',
    'Your contacts are notified and the alert is saved in History.',
  ];

  static const List<String> technologies = [
    'Raspberry Pi and ESP32',
    'Whisper (whisper.cpp) for offline speech recognition',
    'Python',
    'Flutter (this app)',
    'Firebase (Firestore, Authentication, notifications)',
    'Flask website',
  ];

  static const List<String> team = [
    'April Dianne D. Escuadro',
    'Engel B. Bellita',
    'Josh Neo Ylaya',
    'Lemuel Alonso',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('About ALISTO')),
      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Text(
                      'ALISTO',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Help, Always Within Reach.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version $kAppVersion',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _AboutHeading('What is ALISTO?'),
              Text(
                'ALISTO is an offline emergency response system made to help '
                'elderly people during emergencies. It understands emergency '
                'voice commands in Cebuano (Bisaya) without needing an '
                'internet connection, then alerts the family and the barangay '
                'health worker.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              const _AboutHeading('Key features'),
              const _Bullets(features),
              const SizedBox(height: 18),
              const _AboutHeading('How it works'),
              const _Bullets(howItWorks, numbered: true),
              const SizedBox(height: 18),
              const _AboutHeading('Technologies used'),
              const _Bullets(technologies),
              const SizedBox(height: 18),
              const _AboutHeading('Development team'),
              const _Bullets(team),
              const SizedBox(height: 14),
              Text(
                'Capstone project, BSIT, University of Cebu Main.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutHeading extends StatelessWidget {
  final String text;
  const _AboutHeading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  final bool numbered;
  const _Bullets(this.items, {this.numbered = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    numbered ? '${i + 1}.' : '•',
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ),
                Expanded(
                  child: Text(
                    items[i],
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------
// REPORT A PROBLEM
// ---------------------------------------------------------
class ReportProblemScreen extends StatefulWidget {
  /// Pre-fills the optional reply email.
  final String initialEmail;
  const ReportProblemScreen({super.key, this.initialEmail = ''});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  late final TextEditingController _description = TextEditingController();
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );

  // One id per report, kept for retries: sending again replaces the same
  // report instead of making a duplicate.
  final String _threadId = SupportService.newThreadId();

  ReportCategory? _category;
  String? _subKey;
  bool _sending = false;
  String? _error;
  String? _ticketNo;

  @override
  void dispose() {
    _description.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final problem = SupportService.validate(
      category: _category,
      subKey: _subKey,
      description: _description.text,
      replyEmail: _email.text,
    );
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    if (SupportService.tooManyRecent()) {
      setState(
        () => _error =
            'You sent several reports just now. Please wait a few minutes.',
      );
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final ticket = await SupportService.submitProblemReport(
        threadId: _threadId,
        category: _category!,
        subKey: _subKey,
        description: _description.text,
        replyEmail: _email.text,
      );
      if (!mounted) return;
      setState(() => _ticketNo = ticket);
    } on TimeoutException {
      if (!mounted) return;
      setState(
        () => _error =
            'We could not reach the server. Check your internet and try again.',
      );
    } catch (e) {
      if (!mounted) return;
      final text = e.toString();
      setState(
        () => _error = text.contains('permission-denied')
            ? 'This report could not be sent right now. Please try again later.'
            : 'Could not send your report. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Report a Problem')),
      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          child: _ticketNo != null ? _sentView(context) : _formView(context),
        ),
      ),
    );
  }

  Widget _sentView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 64,
          color: AppColors.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Report sent',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Thank you. Your report $_ticketNo was sent to the ALISTO team. '
          'You can follow it, and read the reply, in History > System.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Done',
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
    );
  }

  Widget _formView(BuildContext context) {
    final sub = _category;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'What is the problem about?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Tell us so we can fix it.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in SupportService.reportCategories)
              ChoiceChip(
                label: Text(c.label),
                selected: _category?.key == c.key,
                onSelected: _sending
                    ? null
                    : (_) => setState(() {
                        _category = c;
                        _subKey = null;
                        _error = null;
                      }),
              ),
          ],
        ),
        if (sub != null && sub.subs.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'What best describes it?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final entry in sub.subs.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _sending
                    ? null
                    : () => setState(() {
                        _subKey = entry.key;
                        _error = null;
                      }),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: _subKey == entry.key
                      ? AppColors.primary.withOpacity(0.08)
                      : null,
                  borderColor: _subKey == entry.key ? AppColors.primary : null,
                  child: Row(
                    children: [
                      Icon(
                        _subKey == entry.key
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 20,
                        color: _subKey == entry.key
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
        const SizedBox(height: 18),
        Text(
          'Describe the problem',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _description,
          enabled: !_sending,
          minLines: 4,
          maxLines: 8,
          maxLength: SupportService.descriptionMax,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'What happened? What did you expect?',
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Reply email (optional)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _email,
          enabled: !_sending,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'you@example.com'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: AppColors.error, fontSize: 13),
          ),
        ],
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Send report',
          loading: _sending,
          onPressed: _send,
        ),
      ],
    );
  }
}
