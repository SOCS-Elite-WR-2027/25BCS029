import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_card.dart';

class DashboardScreen extends StatelessWidget {
  final List<RevisionReminder> reminders;
  final List<Mistake> mistakes;
  final List<StudyTask> plan;
  final void Function(String id) onToggleReminder;
  final void Function(RevisionReminder reminder) onAddReminder;
  final void Function(int tabIndex) onNavigate;

  const DashboardScreen({
    super.key,
    required this.reminders,
    required this.mistakes,
    required this.plan,
    required this.onToggleReminder,
    required this.onAddReminder,
    required this.onNavigate,
  });

  double get _overallProgress {
    final subjects = AppData.subjects;
    if (subjects.isEmpty) return 0;
    final total = subjects.fold<double>(0, (s, sub) => s + sub.progress);
    return total / subjects.length / 100.0;
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = [...reminders]
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final pendingReminders = upcoming.where((r) => !r.isDone).take(3).toList();
    final completedTasks = plan.where((t) => t.isDone).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),
          _buildProgressCard(context, completedTasks),
          const SizedBox(height: 20),
          _buildQuickActions(context),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Your subjects',
            subtitle: 'Pick a subject and keep building momentum.',
            child: Column(
              children: [
                for (int i = 0; i < AppData.subjects.length; i++) ...[
                  _SubjectTile(subject: AppData.subjects[i]),
                  if (i != AppData.subjects.length - 1)
                    const Divider(height: 20),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Upcoming revision reminders',
            subtitle: 'Spaced repetition helps you remember longer.',
            trailing: TextButton.icon(
              onPressed: () => _showAddReminder(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
            child: pendingReminders.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'You\'re all caught up! Add a reminder to plan your next revision.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                  )
                : Column(
                    children: [
                      for (final r in pendingReminders)
                        _ReminderRow(
                          reminder: r,
                          onToggle: () => onToggleReminder(r.id),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          _buildWeakAreaHint(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFDCEFE6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.school_rounded, color: AppTheme.primary, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good day, ${AppData.studentName} 👋',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.text,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ready to make today\'s study count?',
                style: TextStyle(fontSize: 14, color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(BuildContext context, int completedTasks) {
    final totalTasks = plan.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            ProgressRing(
              value: _overallProgress,
              label: '${(_overallProgress * 100).round()}%',
              sublabel: 'overall',
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily study progress',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completedTasks of $totalTasks study tasks completed today.',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: totalTasks == 0 ? 0 : completedTasks / totalTasks,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE3ECE7),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${mistakes.length} mistake${mistakes.length == 1 ? '' : 's'} to review',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.text,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.quiz_outlined,
                label: 'Take a quiz',
                color: const Color(0xFFE9F4EF),
                iconColor: AppTheme.primary,
                onTap: () => onNavigate(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                icon: Icons.timer_outlined,
                label: 'Mock test',
                color: const Color(0xFFFFF4E2),
                iconColor: const Color(0xFFD98324),
                onTap: () => onNavigate(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                icon: Icons.track_changes_outlined,
                label: 'Study plan',
                color: const Color(0xFFEAF2F8),
                iconColor: const Color(0xFF3A7CA5),
                onTap: () => onNavigate(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeakAreaHint(BuildContext context) {
    if (mistakes.isEmpty) return const SizedBox.shrink();
    // find most common chapter
    final counts = <String, int>{};
    for (final m in mistakes) {
      final key = '${m.subject} · ${m.chapter}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final top = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final focus = top.first.key;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF5D9B5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFFD98324)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Focus suggestion',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You\'ve missed a few questions in $focus. A short revision session can help.',
                  style: const TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddReminder(BuildContext context) {
    final subject = ValueNotifier<String>(AppData.subjects.first.name);
    final chapterController = TextEditingController();
    final topicController = TextEditingController();
    String when = 'Tomorrow';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (ctx, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add revision reminder',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: subject.value,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: AppData.subjects
                        .map((s) => DropdownMenuItem(value: s.name, child: Text(s.name)))
                        .toList(),
                    onChanged: (v) => setModalState(() => subject.value = v ?? subject.value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: chapterController,
                    decoration: const InputDecoration(labelText: 'Chapter (e.g. Algebra Basics)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: topicController,
                    decoration: const InputDecoration(labelText: 'Topic to revise'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: when,
                    decoration: const InputDecoration(labelText: 'When'),
                    items: const [
                      DropdownMenuItem(value: 'Today', child: Text('Today')),
                      DropdownMenuItem(value: 'Tomorrow', child: Text('Tomorrow')),
                      DropdownMenuItem(value: 'In 3 days', child: Text('In 3 days')),
                      DropdownMenuItem(value: 'In 7 days', child: Text('In 7 days')),
                    ],
                    onChanged: (v) => setModalState(() => when = v ?? when),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final topic = topicController.text.trim();
                        if (topic.isEmpty) return;
                        final now = DateTime.now();
                        final days = switch (when) {
                          'Today' => 0,
                          'Tomorrow' => 1,
                          'In 3 days' => 3,
                          'In 7 days' => 7,
                          _ => 1,
                        };
                        onAddReminder(
                          RevisionReminder(
                            id: 'r${DateTime.now().millisecondsSinceEpoch}',
                            subject: subject.value,
                            chapter: chapterController.text.trim().isEmpty
                                ? 'General revision'
                                : chapterController.text.trim(),
                            topic: topic,
                            dueAt: DateTime(now.year, now.month, now.day).add(Duration(days: days, hours: 18)),
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save reminder'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final Subject subject;
  const _SubjectTile({required this.subject});

  @override
  Widget build(BuildContext context) {
    final pct = subject.progress.round();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: subject.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(subject.icon, color: subject.color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppTheme.text,
                      ),
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: subject.color,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subject.chapters.map((c) => c.name).join(' • '),
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: subject.progress / 100,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFEAEFEC),
                  valueColor: AlwaysStoppedAnimation<Color>(subject.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReminderRow extends StatelessWidget {
  final RevisionReminder reminder;
  final VoidCallback onToggle;
  const _ReminderRow({required this.reminder, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: reminder.isDone ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: reminder.isDone ? AppTheme.primary : const Color(0xFFB9C8C1),
                ),
              ),
              child: reminder.isDone
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${reminder.subject}: ${reminder.topic}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: reminder.isDone ? AppTheme.muted : AppTheme.text,
                    decoration: reminder.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reminder.chapter,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: reminder.dueLabel == 'Today'
                  ? const Color(0xFFFFF0E0)
                  : const Color(0xFFEEF5F1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              reminder.dueLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: reminder.dueLabel == 'Today'
                    ? const Color(0xFFD98324)
                    : AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
