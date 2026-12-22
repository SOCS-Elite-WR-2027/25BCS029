import 'dart:async';
import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class MockTestScreen extends StatefulWidget {
  final void Function(List<Mistake> mistakes) onMistakes;

  const MockTestScreen({super.key, required this.onMistakes});

  @override
  State<MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<MockTestScreen> {
  MockTest? _selectedTest;
  bool _started = false;
  bool _finished = false;
  int _remainingSeconds = 0;
  Timer? _timer;
  int _index = 0;
  final Map<String, int> _answers = {};
  int _score = 0;
  final List<Mistake> _sessionMistakes = [];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTest(MockTest test) {
    _timer?.cancel();
    setState(() {
      _selectedTest = test;
      _started = true;
      _finished = false;
      _remainingSeconds = test.durationMinutes * 60;
      _index = 0;
      _answers.clear();
      _score = 0;
      _sessionMistakes.clear();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        t.cancel();
        _submit();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _selectAnswer(String questionId, int optionIndex) {
    if (_finished) return;
    setState(() {
      _answers[questionId] = optionIndex;
    });
  }

  void _submit() {
    _timer?.cancel();
    final test = _selectedTest;
    if (test == null) return;
    int score = 0;
    final mistakes = <Mistake>[];
    for (final q in test.questions) {
      final ans = _answers[q.id];
      if (ans == q.correctIndex) {
        score++;
      } else {
        final chapter = AppData.chapterById(q.chapterId);
        final subject = _subjectNameForChapter(q.chapterId);
        mistakes.add(
          Mistake(
            id: 'mock_${DateTime.now().millisecondsSinceEpoch}_${q.id}',
            subject: subject,
            chapter: chapter?.name ?? 'Chapter',
            topic: q.topic,
            question: q.text,
            yourAnswer: ans == null ? 'Not answered' : q.options[ans],
            correctAnswer: q.options[q.correctIndex],
            explanation: q.explanation,
            date: DateTime.now(),
          ),
        );
      }
    }
    setState(() {
      _score = score;
      _sessionMistakes
        ..clear()
        ..addAll(mistakes);
      _finished = true;
      _started = false;
    });
    widget.onMistakes(mistakes);
  }

  String _subjectNameForChapter(String chapterId) {
    for (final s in AppData.subjects) {
      for (final c in s.chapters) {
        if (c.id == chapterId) return s.name;
      }
    }
    return 'General';
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _selectedTest = null;
      _started = false;
      _finished = false;
      _remainingSeconds = 0;
      _index = 0;
      _answers.clear();
      _score = 0;
      _sessionMistakes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Timed Mock Tests',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.text),
          ),
          const SizedBox(height: 4),
          const Text(
            'Practice under exam conditions with a countdown timer.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          if (!_started && !_finished) _buildTestPicker(),
          if (_started && _selectedTest != null) _buildTestInProgress(),
          if (_finished && _selectedTest != null) _buildResult(),
        ],
      ),
    );
  }

  Widget _buildTestPicker() {
    final tests = AppData.mockTests();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose a mock test',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
        ),
        const SizedBox(height: 12),
        for (final test in tests) ...[
          _TestCard(test: test, onStart: () => _startTest(test)),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F8F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0EAE5)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.primary, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your score and mistakes will be saved for review after you submit.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTestInProgress() {
    final test = _selectedTest!;
    final q = test.questions[_index];
    final total = test.questions.length;
    final isLowTime = _remainingSeconds <= 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isLowTime ? const Color(0xFFFFF3F2) : const Color(0xFFEEF5F1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isLowTime ? const Color(0xFFF2D0CD) : const Color(0xFFD5E7DD),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer_outlined,
                color: isLowTime ? AppTheme.danger : AppTheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      test.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Question ${_index + 1} of $total',
                      style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _formatTime(_remainingSeconds),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isLowTime ? AppTheme.danger : AppTheme.primaryDark,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F2EA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    q.topic,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB07A2A),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  q.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.text,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                for (int i = 0; i < q.options.length; i++) ...[
                  _MockOption(
                    label: String.fromCharCode(65 + i),
                    text: q.options[i],
                    selected: _answers[q.id] == i,
                    onTap: () => _selectAnswer(q.id, i),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (_index > 0)
                      OutlinedButton(
                        onPressed: () => setState(() => _index--),
                        child: const Text('Back'),
                      ),
                    const Spacer(),
                    if (_index < total - 1)
                      ElevatedButton(
                        onPressed: () => setState(() => _index++),
                        child: const Text('Next'),
                      )
                    else
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD98324)),
                        child: const Text('Submit test'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildQuestionNavigator(total),
      ],
    );
  }

  Widget _buildQuestionNavigator(int total) {
    final test = _selectedTest!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < total; i++)
          InkWell(
            onTap: () => setState(() => _index = i),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == _index
                    ? AppTheme.primary
                    : _answers.containsKey(test.questions[i].id)
                        ? const Color(0xFFDCEFE6)
                        : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: i == _index ? AppTheme.primary : const Color(0xFFDCE6E1),
                ),
              ),
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: i == _index ? Colors.white : AppTheme.text,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResult() {
    final test = _selectedTest!;
    final total = test.questions.length;
    final percent = total == 0 ? 0 : (_score / total * 100).round();
    final passed = percent >= 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  passed ? Icons.emoji_events_outlined : Icons.menu_book_outlined,
                  size: 56,
                  color: passed ? AppTheme.success : AppTheme.accent,
                ),
                const SizedBox(height: 12),
                Text(
                  passed ? 'Great job!' : 'Good practice!',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.text),
                ),
                const SizedBox(height: 6),
                Text(
                  test.title,
                  style: const TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _ResultStat(label: 'Score', value: '$_score / $total')),
                    const SizedBox(width: 12),
                    Expanded(child: _ResultStat(label: 'Percentage', value: '$percent%')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ResultStat(
                        label: 'Result',
                        value: passed ? 'Pass' : 'Review',
                        valueColor: passed ? AppTheme.success : AppTheme.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _reset,
                    child: const Text('Back to tests'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Answer review',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.text),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < test.questions.length; i++) ...[
          _ReviewTile(
            index: i + 1,
            question: test.questions[i],
            selected: _answers[test.questions[i].id],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TestCard extends StatelessWidget {
  final MockTest test;
  final VoidCallback onStart;
  const _TestCard({required this.test, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.assignment_outlined, color: Color(0xFFD98324)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    test.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${test.subject} • ${test.questions.length} questions • ${test.durationMinutes} min',
                    style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MockOption extends StatelessWidget {
  final String label;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const _MockOption({
    required this.label,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF1F8F5) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primary : const Color(0xFFDCE6E1),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppTheme.primary : const Color(0xFFF2F6F4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppTheme.muted,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: const TextStyle(fontSize: 14, color: AppTheme.text)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _ResultStat({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final int index;
  final Question question;
  final int? selected;
  const _ReviewTile({required this.index, required this.question, required this.selected});

  @override
  Widget build(BuildContext context) {
    final isCorrect = selected == question.correctIndex;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? AppTheme.success : AppTheme.danger,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Q$index. ${question.text}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your answer: ${selected == null ? 'Not answered' : question.options[selected!]}',
              style: TextStyle(
                fontSize: 13,
                color: isCorrect ? AppTheme.success : AppTheme.danger,
              ),
            ),
            if (!isCorrect)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Correct answer: ${question.options[question.correctIndex]}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.success),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              question.explanation,
              style: const TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
