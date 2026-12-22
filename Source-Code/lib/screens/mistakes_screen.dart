import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class MistakesScreen extends StatelessWidget {
  final List<Mistake> mistakes;

  const MistakesScreen({super.key, required this.mistakes});

  Map<String, List<Mistake>> get _byChapter {
    final map = <String, List<Mistake>>{};
    for (final m in mistakes) {
      final key = '${m.subject} · ${m.chapter}';
      map.putIfAbsent(key, () => []).add(m);
    }
    return map;
  }

  Map<String, int> get _topicCounts {
    final map = <String, int>{};
    for (final m in mistakes) {
      final key = '${m.chapter} — ${m.topic}';
      map[key] = (map[key] ?? 0) + 1;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _byChapter;
    final topics = _topicCounts;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mistake Analysis',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.text),
          ),
          const SizedBox(height: 4),
          const Text(
            'Review what went wrong and turn mistakes into progress.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          _buildSummary(),
          const SizedBox(height: 20),
          if (mistakes.isEmpty)
            _buildEmpty()
          else ...[
            _buildWeakAreas(topics),
            const SizedBox(height: 20),
            const Text(
              'Mistakes by chapter',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.text),
            ),
            const SizedBox(height: 10),
            for (final entry in grouped.entries) ...[
              _ChapterGroup(title: entry.key, mistakes: entry.value),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final chapterCount = _byChapter.length;
    final topicCount = _topicCounts.length;
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            icon: Icons.close_rounded,
            iconColor: AppTheme.danger,
            bg: const Color(0xFFFFF3F2),
            value: '${mistakes.length}',
            label: 'Mistakes to review',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            icon: Icons.menu_book_outlined,
            iconColor: const Color(0xFFD98324),
            bg: const Color(0xFFFFF7ED),
            value: '$chapterCount',
            label: 'Chapters affected',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            icon: Icons.bubble_chart_outlined,
            iconColor: const Color(0xFF3A7CA5),
            bg: const Color(0xFFF0F6FA),
            value: '$topicCount',
            label: 'Weak topics',
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6ECE9)),
      ),
      child: const Column(
        children: [
          Icon(Icons.celebration_outlined, size: 48, color: AppTheme.success),
          SizedBox(height: 12),
          Text(
            'No mistakes recorded yet',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
          ),
          SizedBox(height: 6),
          Text(
            'Take a quiz or mock test and any mistakes will appear here with explanations.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildWeakAreas(Map<String, int> topics) {
    final top = topics.entries.take(4).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.track_changes, color: AppTheme.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Weak areas to focus on',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.text),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'These topics need the most attention based on your mistakes.',
              style: TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
            const SizedBox(height: 14),
            for (final entry in top) ...[
              _WeakTopicRow(topic: entry.key, count: entry.value, max: top.first.value),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final String value;
  final String label;

  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.bg,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6ECE9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.text),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.muted, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class _WeakTopicRow extends StatelessWidget {
  final String topic;
  final int count;
  final int max;
  const _WeakTopicRow({required this.topic, required this.count, required this.max});

  @override
  Widget build(BuildContext context) {
    final ratio = max == 0 ? 0.0 : count / max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                topic,
                style: const TextStyle(fontSize: 13, color: AppTheme.text, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              '$count ${count == 1 ? 'mistake' : 'mistakes'}',
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: const Color(0xFFF0EAEA),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE07A6F)),
          ),
        ),
      ],
    );
  }
}

class _ChapterGroup extends StatelessWidget {
  final String title;
  final List<Mistake> mistakes;
  const _ChapterGroup({required this.title, required this.mistakes});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.error_outline, color: AppTheme.danger, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.text),
          ),
          subtitle: Text(
            '${mistakes.length} ${mistakes.length == 1 ? 'mistake' : 'mistakes'}',
            style: const TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          children: [
            for (int i = 0; i < mistakes.length; i++) ...[
              _MistakeDetail(mistake: mistakes[i]),
              if (i != mistakes.length - 1) const Divider(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class _MistakeDetail extends StatelessWidget {
  final Mistake mistake;
  const _MistakeDetail({required this.mistake});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F2EA),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            mistake.topic,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB07A2A)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          mistake.question,
          style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.text, height: 1.35),
        ),
        const SizedBox(height: 10),
        _AnswerLine(
          label: 'Your answer',
          value: mistake.yourAnswer,
          color: AppTheme.danger,
          icon: Icons.close,
        ),
        const SizedBox(height: 6),
        _AnswerLine(
          label: 'Correct answer',
          value: mistake.correctAnswer,
          color: AppTheme.success,
          icon: Icons.check,
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F8F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mistake.explanation,
                  style: const TextStyle(fontSize: 12, color: AppTheme.text, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnswerLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _AnswerLine({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        SizedBox(
          width: 100,
          child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
