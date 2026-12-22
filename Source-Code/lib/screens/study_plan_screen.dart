import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class StudyPlanScreen extends StatelessWidget {
  final List<StudyTask> plan;
  final List<Mistake> mistakes;
  final void Function(String id) onToggle;

  const StudyPlanScreen({
    super.key,
    required this.plan,
    required this.mistakes,
    required this.onToggle,
  });

  List<_Recommendation> get _recommendations {
    final counts = <String, int>{};
    final subjectByChapter = <String, String>{};
    for (final m in mistakes) {
      counts[m.chapter] = (counts[m.chapter] ?? 0) + 1;
      subjectByChapter[m.chapter] = m.subject;
    }
    final entries = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(3).map((e) {
      final subject = subjectByChapter[e.key] ?? 'General';
      final priority = e.value >= 2 ? 'High' : 'Medium';
      return _Recommendation(
        subject: subject,
        chapter: e.key,
        reason: '${e.value} recent ${e.value == 1 ? 'mistake' : 'mistakes'} — review and practice.',
        priority: priority,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final completed = plan.where((t) => t.isDone).length;
    final total = plan.length;
    final progress = total == 0 ? 0.0 : completed / total;
    final recommendations = _recommendations;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal Study Plan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.text),
          ),
          const SizedBox(height: 4),
          const Text(
            'A simple plan built around your weak areas and daily goals.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          _buildProgressCard(completed, total, progress),
          const SizedBox(height: 20),
          _buildTodayTargets(),
          const SizedBox(height: 20),
          _buildRecommendations(recommendations),
          const SizedBox(height: 20),
          _buildTip(),
        ],
      ),
    );
  }

  Widget _buildProgressCard(int completed, int total, double progress) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F4EF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.insights_outlined, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Today\'s progress',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$completed of $total tasks completed',
                        style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: const Color(0xFFE3ECE7),
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              progress >= 1.0
                  ? 'All done for today — great consistency!'
                  : 'Keep going. Small steps add up.',
              style: const TextStyle(fontSize: 13, color: AppTheme.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayTargets() {
    final totalMinutes = plan.fold<int>(0, (sum, t) => sum + t.minutes);
    final doneMinutes = plan.where((t) => t.isDone).fold<int>(0, (sum, t) => sum + t.minutes);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily study targets',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.text),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tick off tasks as you complete them.',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F8F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$doneMinutes / $totalMinutes min',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (int i = 0; i < plan.length; i++) ...[
              _TaskRow(task: plan[i], onToggle: () => onToggle(plan[i].id)),
              if (i != plan.length - 1) const Divider(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendations(List<_Recommendation> recommendations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recommended focus (based on weak areas)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.text),
              ),
            ),
            if (recommendations.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3F2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Personalized',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.danger),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (recommendations.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF8F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.check_circle_outline, color: AppTheme.success),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No weak areas detected yet. Take a quiz or mock test to generate personalized recommendations.',
                      style: TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final r in recommendations) ...[
            _RecommendationCard(rec: r),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buildTip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF5F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E7DD)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tips_and_updates_outlined, color: AppTheme.primary),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Study tip',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
                ),
                SizedBox(height: 4),
                Text(
                  'Use spaced repetition: review a topic today, then again in 2 days, then in a week. '
                  'Short, regular sessions beat one long cram.',
                  style: TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final StudyTask task;
  final VoidCallback onToggle;
  const _TaskRow({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: task.isDone ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: task.isDone ? AppTheme.primary : const Color(0xFFB9C8C1),
                ),
              ),
              child: task.isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: task.isDone ? AppTheme.muted : AppTheme.text,
                      decoration: task.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${task.subject} • ${task.chapter} • ${task.minutes} min',
                    style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                  if (task.reason.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.reason,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF8A6A3D)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Recommendation {
  final String subject;
  final String chapter;
  final String reason;
  final String priority;
  const _Recommendation({
    required this.subject,
    required this.chapter,
    required this.reason,
    required this.priority,
  });
}

class _RecommendationCard extends StatelessWidget {
  final _Recommendation rec;
  const _RecommendationCard({required this.rec});

  @override
  Widget build(BuildContext context) {
    final high = rec.priority == 'High';
    final color = high ? AppTheme.danger : AppTheme.accent;
    final bg = high ? const Color(0xFFFFF3F2) : const Color(0xFFFFF8EE);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.priority_high_rounded, color: color, size: 20),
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
                          rec.chapter,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          rec.priority,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(rec.subject, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
                  const SizedBox(height: 6),
                  Text(rec.reason, style: const TextStyle(fontSize: 12, color: AppTheme.text, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
