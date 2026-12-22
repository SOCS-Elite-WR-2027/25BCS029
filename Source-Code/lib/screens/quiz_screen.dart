import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final void Function(List<Mistake> mistakes) onMistakes;

  const QuizScreen({super.key, required this.onMistakes});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _selectedSubjectId = AppData.subjects.first.id;
  String? _selectedChapterId;
  int _questionIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _score = 0;
  final List<Mistake> _sessionMistakes = [];
  bool _finished = false;

  Subject get _subject => AppData.subjectById(_selectedSubjectId)!;

  List<Question> get _questions {
    final chapterId = _selectedChapterId;
    if (chapterId == null) return [];
    return AppData.questionsByChapter[chapterId] ?? [];
  }

  void _selectSubject(String id) {
    setState(() {
      _selectedSubjectId = id;
      _selectedChapterId = null;
      _resetQuizState();
    });
  }

  void _selectChapter(String id) {
    setState(() {
      _selectedChapterId = id;
      _resetQuizState();
    });
  }

  void _resetQuizState() {
    _questionIndex = 0;
    _selectedOption = null;
    _answered = false;
    _score = 0;
    _sessionMistakes.clear();
    _finished = false;
  }

  void _submitAnswer() {
    if (_selectedOption == null || _answered) return;
    final q = _questions[_questionIndex];
    final isCorrect = _selectedOption == q.correctIndex;
    setState(() {
      _answered = true;
      if (isCorrect) {
        _score++;
      } else {
        final chapter = AppData.chapterById(q.chapterId);
        final subject = AppData.subjectByName(_subject.name);
        _sessionMistakes.add(
          Mistake(
            id: 'm_${DateTime.now().millisecondsSinceEpoch}_${q.id}',
            subject: subject?.name ?? _subject.name,
            chapter: chapter?.name ?? 'Chapter',
            topic: q.topic,
            question: q.text,
            yourAnswer: q.options[_selectedOption!],
            correctAnswer: q.options[q.correctIndex],
            explanation: q.explanation,
            date: DateTime.now(),
          ),
        );
      }
    });
  }

  void _next() {
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      setState(() {
        _finished = true;
      });
      widget.onMistakes(List<Mistake>.from(_sessionMistakes));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chapter-wise Quiz',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.text),
          ),
          const SizedBox(height: 4),
          const Text(
            'Practice by chapter, learn from explanations, and track your score.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          _buildSubjectPicker(),
          const SizedBox(height: 16),
          _buildChapterPicker(),
          const SizedBox(height: 20),
          if (_selectedChapterId == null)
            _buildEmptyState()
          else if (_finished)
            _buildResult()
          else
            _buildQuestionCard(),
        ],
      ),
    );
  }

  Widget _buildSubjectPicker() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppData.subjects.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = AppData.subjects[i];
          final selected = s.id == _selectedSubjectId;
          return ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(s.icon, size: 18, color: selected ? Colors.white : AppTheme.muted),
                const SizedBox(width: 6),
                Text(s.name),
              ],
            ),
            selected: selected,
            onSelected: (_) => _selectSubject(s.id),
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppTheme.text,
              fontWeight: FontWeight.w600,
            ),
            selectedColor: AppTheme.primary,
            backgroundColor: Colors.white,
            side: BorderSide(color: selected ? AppTheme.primary : const Color(0xFFDCE6E1)),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  Widget _buildChapterPicker() {
    final chapters = _subject.chapters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose a chapter',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.text),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in chapters)
              _ChapterPill(
                chapter: c,
                selected: c.id == _selectedChapterId,
                onTap: () => _selectChapter(c.id),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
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
          Icon(Icons.touch_app_outlined, size: 48, color: Color(0xFF9BB5A8)),
          SizedBox(height: 12),
          Text(
            'Select a chapter to start practicing',
            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.text),
          ),
          SizedBox(height: 6),
          Text(
            'Questions, explanations, and your score will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    final questions = _questions;
    if (questions.isEmpty) {
      return _buildEmptyState();
    }
    final q = questions[_questionIndex];
    final progress = (_questionIndex + 1) / questions.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Question ${_questionIndex + 1} of ${questions.length}',
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF5F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Score: $_score',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: const Color(0xFFE6ECE9),
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
            ),
            const SizedBox(height: 18),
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
              _OptionTile(
                label: String.fromCharCode(65 + i),
                text: q.options[i],
                selected: _selectedOption == i,
                correct: _answered && i == q.correctIndex,
                incorrect: _answered && _selectedOption == i && i != q.correctIndex,
                dimmed: _answered && i != q.correctIndex && _selectedOption != i,
                onTap: _answered ? null : () => setState(() => _selectedOption = i),
              ),
              const SizedBox(height: 10),
            ],
            if (_answered) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _selectedOption == q.correctIndex
                      ? const Color(0xFFEDF8F2)
                      : const Color(0xFFFFF3F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedOption == q.correctIndex
                        ? const Color(0xFFBFE3CF)
                        : const Color(0xFFF2D0CD),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _selectedOption == q.correctIndex
                              ? Icons.check_circle_outline
                              : Icons.info_outline,
                          size: 18,
                          color: _selectedOption == q.correctIndex
                              ? AppTheme.success
                              : AppTheme.danger,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedOption == q.correctIndex ? 'Correct!' : 'Not quite',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _selectedOption == q.correctIndex
                                ? AppTheme.success
                                : AppTheme.danger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      q.explanation,
                      style: const TextStyle(color: AppTheme.text, height: 1.4, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (!_answered)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectedOption == null ? null : _submitAnswer,
                      child: const Text('Check answer'),
                    ),
                  )
                else
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(
                        _questionIndex < questions.length - 1 ? 'Next question' : 'See results',
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    final total = _questions.length;
    final percent = total == 0 ? 0 : (_score / total * 100).round();
    String message;
    IconData icon;
    Color color;
    if (percent >= 80) {
      message = 'Excellent work! You really know this chapter.';
      icon = Icons.emoji_events_outlined;
      color = AppTheme.success;
    } else if (percent >= 50) {
      message = 'Good effort! A little more practice will make it perfect.';
      icon = Icons.thumb_up_outlined;
      color = AppTheme.accent;
    } else {
      message = 'Keep going — review the explanations and try again.';
      icon = Icons.auto_stories_outlined;
      color = const Color(0xFF3A7CA5);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 56, color: color),
            const SizedBox(height: 12),
            const Text(
              'Quiz complete!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.text),
            ),
            const SizedBox(height: 8),
            Text(
              'You scored $_score out of $total ($percent%)',
              style: const TextStyle(fontSize: 16, color: AppTheme.muted),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : _score / total,
                minHeight: 10,
                backgroundColor: const Color(0xFFE6ECE9),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.text, height: 1.4),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(_resetQuizState),
                    child: const Text('Try again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedChapterId = null;
                        _resetQuizState();
                      });
                    },
                    child: const Text('New chapter'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterPill extends StatelessWidget {
  final Chapter chapter;
  final bool selected;
  final VoidCallback onTap;
  const _ChapterPill({required this.chapter, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppTheme.primary : const Color(0xFFDCE6E1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              chapter.name,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.text,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${chapter.totalQuestions} questions • ${chapter.progressPercent}% done',
              style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.white.withValues(alpha: 0.9) : AppTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final bool selected;
  final bool correct;
  final bool incorrect;
  final bool dimmed;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.selected,
    required this.correct,
    required this.incorrect,
    required this.dimmed,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color border = const Color(0xFFDCE6E1);
    Color bg = Colors.white;
    Color labelBg = const Color(0xFFF2F6F4);
    Color labelColor = AppTheme.muted;

    if (correct) {
      border = AppTheme.success;
      bg = const Color(0xFFF0FAF4);
      labelBg = AppTheme.success;
      labelColor = Colors.white;
    } else if (incorrect) {
      border = AppTheme.danger;
      bg = const Color(0xFFFFF6F5);
      labelBg = AppTheme.danger;
      labelColor = Colors.white;
    } else if (selected) {
      border = AppTheme.primary;
      bg = const Color(0xFFF1F8F5);
      labelBg = AppTheme.primary;
      labelColor = Colors.white;
    }

    return Opacity(
      opacity: dimmed ? 0.6 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: selected || correct || incorrect ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: labelBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: TextStyle(fontWeight: FontWeight.w700, color: labelColor, fontSize: 13),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 14, color: AppTheme.text, height: 1.3),
                ),
              ),
              if (correct)
                const Icon(Icons.check_circle, color: AppTheme.success, size: 20)
              else if (incorrect)
                const Icon(Icons.cancel, color: AppTheme.danger, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
