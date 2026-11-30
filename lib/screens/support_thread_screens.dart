import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/support_threads.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// Read-only view of the conversations with the ALISTO team (problem reports,
// support requests, care-plan payments), shown in History > System.

IconData _iconFor(String type) => switch (type) {
  'report' => Icons.report_problem_rounded,
  'support' => Icons.headset_mic_rounded,
  'care_plan' => Icons.credit_card_rounded,
  _ => Icons.mail_rounded,
};

Color _colorFor(String type) => switch (type) {
  'report' => Accent.yellow,
  'support' => Accent.blue,
  'care_plan' => Accent.purple,
  _ => Accent.blue,
};

/// One line in History > System.
class SupportThreadCard extends StatelessWidget {
  final SupportThread thread;
  const SupportThreadCard({super.key, required this.thread});

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(thread.type);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SupportThreadScreen(thread: thread),
          ),
        ),
        child: AppCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconFor(thread.type), size: 17, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.subject,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        if (thread.hasNewReply) ...[
                          const SizedBox(width: 6),
                          const _Chip('New reply', AppColors.primary, true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        thread.typeLabel,
                        if (thread.ticketNo.isNotEmpty) thread.ticketNo,
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (thread.preview.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        thread.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _Chip(
                          thread.isResolved ? 'Resolved' : 'Open',
                          thread.isResolved ? Accent.green : Accent.yellow,
                          false,
                        ),
                        const Spacer(),
                        if (thread.lastAt != null)
                          Text(
                            SupportThreads.formatTime(thread.lastAt!),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  final bool solid;
  const _Chip(this.text, this.color, this.solid);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: solid ? Colors.white : color,
        ),
      ),
    );
  }
}

/// The messages of one conversation, oldest first. Read only.
class SupportThreadScreen extends StatelessWidget {
  final SupportThread thread;
  const SupportThreadScreen({super.key, required this.thread});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? thread.myUid;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(thread.ticketNo.isEmpty ? 'Message' : thread.ticketNo),
      ),
      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            thread.subject,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${thread.typeLabel} · '
                            '${thread.isResolved ? 'Resolved' : 'Open'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<SupportMessage>>(
                  stream: SupportThreads.messagesStream(thread.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const _Note(
                        'These messages could not be loaded right now.',
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final messages = snapshot.data!;
                    if (messages.isEmpty) {
                      return const _Note('No messages yet.');
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      itemCount: messages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _Bubble(
                        message: messages[i],
                        mine: messages[i].senderId == uid,
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Text(
                  'You can read the replies here. To reply, open the Inbox on '
                  'the ALISTO website.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  const _Note(this.text);

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  final SupportMessage message;
  final bool mine;
  const _Bubble({required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Center(
        child: Text(
          message.body,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }
    final fromTeam = message.senderRole == 'admin';
    final who = mine
        ? 'You'
        : (message.senderName.isNotEmpty
              ? message.senderName
              : (fromTeam ? 'ALISTO Support' : 'Other'));
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: mine
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: mine
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fromTeam && !mine ? '$who · Support' : who,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                message.body,
                style: const TextStyle(fontSize: 13.5, height: 1.35),
              ),
              if (message.at != null) ...[
                const SizedBox(height: 4),
                Text(
                  SupportThreads.formatTime(message.at!),
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
