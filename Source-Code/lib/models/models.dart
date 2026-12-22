import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<Chapter> chapters;

  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.chapters,
  });

  double get progress {
    if (chapters.isEmpty) return 0;
    final total = chapters.fold<int>(0, (sum, c) => sum + c.progressPercent);
    return total / chapters.length;
  }
}

class Chapter {
  final String id;
  final String subjectId;
  final String name;
  final int totalQuestions;
  final int progressPercent; // 0-100

  const Chapter({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.totalQuestions,
    required this.progressPercent,
  });
}

class Question {
  final String id;
  final String chapterId;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String topic;

  const Question({
    required this.id,
    required this.chapterId,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.topic,
  });
}

class RevisionReminder {
  final String id;
  final String subject;
  final String chapter;
  final String topic;
  final DateTime dueAt;
  final bool isDone;

  const RevisionReminder({
    required this.id,
    required this.subject,
    required this.chapter,
    required this.topic,
    required this.dueAt,
    this.isDone = false,
  });

  RevisionReminder copyWith({bool? isDone}) {
    return RevisionReminder(
      id: id,
      subject: subject,
      chapter: chapter,
      topic: topic,
      dueAt: dueAt,
      isDone: isDone ?? this.isDone,
    );
  }

  String get dueLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
    final diff = dueDay.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff < 0) return 'Overdue';
    return 'In $diff days';
  }
}

class Mistake {
  final String id;
  final String subject;
  final String chapter;
  final String topic;
  final String question;
  final String yourAnswer;
  final String correctAnswer;
  final String explanation;
  final DateTime date;

  const Mistake({
    required this.id,
    required this.subject,
    required this.chapter,
    required this.topic,
    required this.question,
    required this.yourAnswer,
    required this.correctAnswer,
    required this.explanation,
    required this.date,
  });
}

class StudyTask {
  final String id;
  final String title;
  final String subject;
  final String chapter;
  final int minutes;
  final bool isDone;
  final String reason;

  const StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.chapter,
    required this.minutes,
    this.isDone = false,
    this.reason = '',
  });

  StudyTask copyWith({bool? isDone}) {
    return StudyTask(
      id: id,
      title: title,
      subject: subject,
      chapter: chapter,
      minutes: minutes,
      isDone: isDone ?? this.isDone,
      reason: reason,
    );
  }
}

class MockTest {
  final String id;
  final String title;
  final String subject;
  final int durationMinutes;
  final List<Question> questions;

  const MockTest({
    required this.id,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    required this.questions,
  });
}
