import 'package:flutter/material.dart';
import '../models/models.dart';

class AppData {
  static const String studentName = 'Aisha';

  static final List<Subject> subjects = [
    Subject(
      id: 'math',
      name: 'Mathematics',
      icon: Icons.calculate_outlined,
      color: const Color(0xFF2F6B4F),
      chapters: const [
        Chapter(
          id: 'math_algebra',
          subjectId: 'math',
          name: 'Algebra Basics',
          totalQuestions: 10,
          progressPercent: 70,
        ),
        Chapter(
          id: 'math_geometry',
          subjectId: 'math',
          name: 'Geometry',
          totalQuestions: 10,
          progressPercent: 45,
        ),
        Chapter(
          id: 'math_fractions',
          subjectId: 'math',
          name: 'Fractions & Decimals',
          totalQuestions: 10,
          progressPercent: 85,
        ),
      ],
    ),
    Subject(
      id: 'sci',
      name: 'Science',
      icon: Icons.science_outlined,
      color: const Color(0xFF3A7CA5),
      chapters: const [
        Chapter(
          id: 'sci_plants',
          subjectId: 'sci',
          name: 'Plant Life',
          totalQuestions: 10,
          progressPercent: 60,
        ),
        Chapter(
          id: 'sci_matter',
          subjectId: 'sci',
          name: 'States of Matter',
          totalQuestions: 10,
          progressPercent: 30,
        ),
        Chapter(
          id: 'sci_force',
          subjectId: 'sci',
          name: 'Force & Motion',
          totalQuestions: 10,
          progressPercent: 55,
        ),
      ],
    ),
    Subject(
      id: 'eng',
      name: 'English',
      icon: Icons.menu_book_outlined,
      color: const Color(0xFFD98324),
      chapters: const [
        Chapter(
          id: 'eng_grammar',
          subjectId: 'eng',
          name: 'Grammar Essentials',
          totalQuestions: 10,
          progressPercent: 80,
        ),
        Chapter(
          id: 'eng_comprehension',
          subjectId: 'eng',
          name: 'Reading Comprehension',
          totalQuestions: 10,
          progressPercent: 50,
        ),
      ],
    ),
  ];

  static final Map<String, List<Question>> questionsByChapter = {
    'math_algebra': const [
      Question(
        id: 'q1',
        chapterId: 'math_algebra',
        topic: 'Linear equations',
        text: 'Solve for x: 2x + 6 = 14',
        options: ['2', '3', '4', '5'],
        correctIndex: 2,
        explanation:
            'Subtract 6 from both sides to get 2x = 8, then divide by 2 to get x = 4.',
      ),
      Question(
        id: 'q2',
        chapterId: 'math_algebra',
        topic: 'Expressions',
        text: 'Simplify: 3a + 4a - 2a',
        options: ['5a', '7a', '9a', 'a'],
        correctIndex: 0,
        explanation: 'Combine like terms: (3 + 4 - 2)a = 5a.',
      ),
      Question(
        id: 'q3',
        chapterId: 'math_algebra',
        topic: 'Order of operations',
        text: 'What is the value of 3 + 4 × 2?',
        options: ['14', '11', '10', '9'],
        correctIndex: 1,
        explanation:
            'Multiply before adding: 4 × 2 = 8, then 3 + 8 = 11.',
      ),
      Question(
        id: 'q4',
        chapterId: 'math_algebra',
        topic: 'Linear equations',
        text: 'If 5x = 35, what is x?',
        options: ['5', '6', '7', '8'],
        correctIndex: 2,
        explanation: 'Divide both sides by 5: x = 35 / 5 = 7.',
      ),
      Question(
        id: 'q5',
        chapterId: 'math_algebra',
        topic: 'Patterns',
        text: 'What is the next number in the pattern: 2, 4, 8, 16, ?',
        options: ['18', '24', '32', '20'],
        correctIndex: 2,
        explanation: 'Each number is multiplied by 2, so 16 × 2 = 32.',
      ),
    ],
    'math_geometry': const [
      Question(
        id: 'q6',
        chapterId: 'math_geometry',
        topic: 'Angles',
        text: 'The sum of angles in a triangle is:',
        options: ['90°', '180°', '270°', '360°'],
        correctIndex: 1,
        explanation: 'The interior angles of any triangle always add up to 180°.',
      ),
      Question(
        id: 'q7',
        chapterId: 'math_geometry',
        topic: 'Shapes',
        text: 'How many sides does a hexagon have?',
        options: ['5', '6', '7', '8'],
        correctIndex: 1,
        explanation: 'A hexagon is a polygon with 6 sides.',
      ),
      Question(
        id: 'q8',
        chapterId: 'math_geometry',
        topic: 'Area',
        text: 'What is the area of a rectangle with length 8 cm and width 3 cm?',
        options: ['11 cm²', '22 cm²', '24 cm²', '16 cm²'],
        correctIndex: 2,
        explanation: 'Area of a rectangle = length × width = 8 × 3 = 24 cm².',
      ),
      Question(
        id: 'q9',
        chapterId: 'math_geometry',
        topic: 'Perimeter',
        text: 'What is the perimeter of a square with side 5 cm?',
        options: ['10 cm', '15 cm', '20 cm', '25 cm'],
        correctIndex: 2,
        explanation: 'Perimeter of a square = 4 × side = 4 × 5 = 20 cm.',
      ),
      Question(
        id: 'q10',
        chapterId: 'math_geometry',
        topic: 'Angles',
        text: 'An angle greater than 90° but less than 180° is called:',
        options: ['Acute', 'Right', 'Obtuse', 'Straight'],
        correctIndex: 2,
        explanation: 'An obtuse angle measures between 90° and 180°.',
      ),
    ],
    'math_fractions': const [
      Question(
        id: 'q11',
        chapterId: 'math_fractions',
        topic: 'Fractions',
        text: 'Which fraction is equivalent to 1/2?',
        options: ['2/6', '3/6', '3/8', '1/4'],
        correctIndex: 1,
        explanation: '3/6 simplifies to 1/2 when you divide numerator and denominator by 3.',
      ),
      Question(
        id: 'q12',
        chapterId: 'math_fractions',
        topic: 'Decimals',
        text: 'What is 0.25 as a fraction?',
        options: ['1/2', '1/3', '1/4', '1/5'],
        correctIndex: 2,
        explanation: '0.25 = 25/100 = 1/4.',
      ),
      Question(
        id: 'q13',
        chapterId: 'math_fractions',
        topic: 'Fractions',
        text: 'What is 1/4 + 2/4?',
        options: ['3/8', '3/4', '2/4', '1/2'],
        correctIndex: 1,
        explanation: 'Add numerators with the same denominator: (1+2)/4 = 3/4.',
      ),
      Question(
        id: 'q14',
        chapterId: 'math_fractions',
        topic: 'Decimals',
        text: 'Which is the largest: 0.3, 0.09, 0.25, 0.19?',
        options: ['0.3', '0.09', '0.25', '0.19'],
        correctIndex: 0,
        explanation: '0.3 is the largest (0.30 > 0.25 > 0.19 > 0.09).',
      ),
    ],
    'sci_plants': const [
      Question(
        id: 'q15',
        chapterId: 'sci_plants',
        topic: 'Photosynthesis',
        text: 'Which gas do plants absorb during photosynthesis?',
        options: ['Oxygen', 'Carbon dioxide', 'Nitrogen', 'Hydrogen'],
        correctIndex: 1,
        explanation:
            'Plants absorb carbon dioxide and release oxygen during photosynthesis.',
      ),
      Question(
        id: 'q16',
        chapterId: 'sci_plants',
        topic: 'Plant parts',
        text: 'Which part of the plant makes food?',
        options: ['Root', 'Stem', 'Leaf', 'Flower'],
        correctIndex: 2,
        explanation: 'Leaves make food for the plant through photosynthesis.',
      ),
      Question(
        id: 'q17',
        chapterId: 'sci_plants',
        topic: 'Photosynthesis',
        text: 'What gives plants their green color?',
        options: ['Chlorophyll', 'Water', 'Soil', 'Sunlight'],
        correctIndex: 0,
        explanation:
            'Chlorophyll is the green pigment in leaves that captures sunlight for photosynthesis.',
      ),
      Question(
        id: 'q18',
        chapterId: 'sci_plants',
        topic: 'Plant needs',
        text: 'Which of these is NOT needed for photosynthesis?',
        options: ['Sunlight', 'Water', 'Carbon dioxide', 'Oxygen'],
        correctIndex: 3,
        explanation:
            'Photosynthesis needs sunlight, water, and carbon dioxide. Oxygen is produced, not needed.',
      ),
    ],
    'sci_matter': const [
      Question(
        id: 'q19',
        chapterId: 'sci_matter',
        topic: 'States of matter',
        text: 'Which state of matter has a fixed shape and fixed volume?',
        options: ['Solid', 'Liquid', 'Gas', 'Plasma'],
        correctIndex: 0,
        explanation: 'Solids have both a fixed shape and a fixed volume.',
      ),
      Question(
        id: 'q20',
        chapterId: 'sci_matter',
        topic: 'Changes of state',
        text: 'The process of a liquid turning into a gas is called:',
        options: ['Freezing', 'Condensation', 'Evaporation', 'Melting'],
        correctIndex: 2,
        explanation: 'Evaporation is when a liquid changes into a gas.',
      ),
      Question(
        id: 'q21',
        chapterId: 'sci_matter',
        topic: 'Changes of state',
        text: 'Ice melting into water is an example of:',
        options: ['Freezing', 'Melting', 'Condensation', 'Evaporation'],
        correctIndex: 1,
        explanation: 'Melting is the change from solid to liquid.',
      ),
      Question(
        id: 'q22',
        chapterId: 'sci_matter',
        topic: 'States of matter',
        text: 'Which state of matter spreads to fill its container completely?',
        options: ['Solid', 'Liquid', 'Gas', 'None of these'],
        correctIndex: 2,
        explanation: 'A gas expands to fill the entire space of its container.',
      ),
    ],
    'sci_force': const [
      Question(
        id: 'q23',
        chapterId: 'sci_force',
        topic: 'Forces',
        text: 'A push or a pull on an object is called a:',
        options: ['Energy', 'Force', 'Speed', 'Mass'],
        correctIndex: 1,
        explanation: 'A force is a push or a pull that can change an object’s motion.',
      ),
      Question(
        id: 'q24',
        chapterId: 'sci_force',
        topic: 'Friction',
        text: 'Which force slows down a moving ball on the ground?',
        options: ['Gravity', 'Magnetism', 'Friction', 'Electricity'],
        correctIndex: 2,
        explanation:
            'Friction between the ball and the ground opposes motion and slows it down.',
      ),
      Question(
        id: 'q25',
        chapterId: 'sci_force',
        topic: 'Gravity',
        text: 'What force pulls objects toward the Earth?',
        options: ['Friction', 'Gravity', 'Magnetism', 'Push'],
        correctIndex: 1,
        explanation: 'Gravity is the force that pulls objects toward the center of the Earth.',
      ),
      Question(
        id: 'q26',
        chapterId: 'sci_force',
        topic: 'Motion',
        text: 'An object at rest will stay at rest unless acted on by a:',
        options: ['Force', 'Color', 'Sound', 'Light'],
        correctIndex: 0,
        explanation:
            'This is Newton’s first law: an object stays at rest unless a force acts on it.',
      ),
    ],
    'eng_grammar': const [
      Question(
        id: 'q27',
        chapterId: 'eng_grammar',
        topic: 'Nouns',
        text: 'Which word is a noun in this sentence: "The cat sat on the mat"?',
        options: ['sat', 'on', 'cat', 'the'],
        correctIndex: 2,
        explanation: '"Cat" is a noun because it names an animal.',
      ),
      Question(
        id: 'q28',
        chapterId: 'eng_grammar',
        topic: 'Verbs',
        text: 'Choose the correct verb: "She ___ to school every day."',
        options: ['go', 'goes', 'going', 'gone'],
        correctIndex: 1,
        explanation:
            'With "she" (third person singular) in present simple, we use "goes".',
      ),
      Question(
        id: 'q29',
        chapterId: 'eng_grammar',
        topic: 'Punctuation',
        text: 'Which punctuation mark ends a question?',
        options: ['Period (.)', 'Comma (,)', 'Question mark (?)', 'Exclamation mark (!)'],
        correctIndex: 2,
        explanation: 'A question mark (?) is used at the end of a question.',
      ),
      Question(
        id: 'q30',
        chapterId: 'eng_grammar',
        topic: 'Adjectives',
        text: 'Which word is an adjective: "The tall tree swayed gently"?',
        options: ['tree', 'swayed', 'tall', 'gently'],
        correctIndex: 2,
        explanation: '"Tall" describes the noun "tree", so it is an adjective.',
      ),
    ],
    'eng_comprehension': const [
      Question(
        id: 'q31',
        chapterId: 'eng_comprehension',
        topic: 'Main idea',
        text: 'What is the "main idea" of a paragraph?',
        options: [
          'The first sentence only',
          'What the paragraph is mostly about',
          'The longest word',
          'The last sentence only',
        ],
        correctIndex: 1,
        explanation:
            'The main idea is the central point the paragraph is mostly about.',
      ),
      Question(
        id: 'q32',
        chapterId: 'eng_comprehension',
        topic: 'Context clues',
        text: 'Context clues help you:',
        options: [
          'Count words',
          'Understand the meaning of unfamiliar words',
          'Write faster',
          'Skip reading',
        ],
        correctIndex: 1,
        explanation:
            'Context clues are hints in the text that help you figure out unfamiliar words.',
      ),
      Question(
        id: 'q33',
        chapterId: 'eng_comprehension',
        topic: 'Inference',
        text: 'When you make an inference, you:',
        options: [
          'Copy the text exactly',
          'Use clues and what you know to figure something out',
          'Ignore the text',
          'Only read the title',
        ],
        correctIndex: 1,
        explanation:
            'An inference combines clues from the text with your own knowledge.',
      ),
      Question(
        id: 'q34',
        chapterId: 'eng_comprehension',
        topic: 'Sequence',
        text: 'Which word signals the order of events?',
        options: ['Because', 'Finally', 'However', 'Although'],
        correctIndex: 1,
        explanation: '"Finally" is a sequence word that shows order.',
      ),
    ],
  };

  static List<RevisionReminder> initialReminders() {
    final now = DateTime.now();
    return [
      RevisionReminder(
        id: 'r1',
        subject: 'Mathematics',
        chapter: 'Algebra Basics',
        topic: 'Linear equations',
        dueAt: DateTime(now.year, now.month, now.day, 17, 0),
      ),
      RevisionReminder(
        id: 'r2',
        subject: 'Science',
        chapter: 'States of Matter',
        topic: 'Changes of state',
        dueAt: DateTime(now.year, now.month, now.day).add(const Duration(days: 1, hours: 10)),
      ),
      RevisionReminder(
        id: 'r3',
        subject: 'English',
        chapter: 'Grammar Essentials',
        topic: 'Verbs and tenses',
        dueAt: DateTime(now.year, now.month, now.day).add(const Duration(days: 2, hours: 16)),
      ),
      RevisionReminder(
        id: 'r4',
        subject: 'Mathematics',
        chapter: 'Geometry',
        topic: 'Angles and shapes',
        dueAt: DateTime(now.year, now.month, now.day).add(const Duration(days: 3, hours: 9)),
      ),
    ];
  }

  static List<Mistake> initialMistakes() {
    final now = DateTime.now();
    return [
      Mistake(
        id: 'm1',
        subject: 'Mathematics',
        chapter: 'Geometry',
        topic: 'Area',
        question: 'What is the area of a rectangle with length 8 cm and width 3 cm?',
        yourAnswer: '22 cm²',
        correctAnswer: '24 cm²',
        explanation: 'Area of a rectangle = length × width = 8 × 3 = 24 cm².',
        date: now.subtract(const Duration(days: 1)),
      ),
      Mistake(
        id: 'm2',
        subject: 'Science',
        chapter: 'States of Matter',
        topic: 'Changes of state',
        question: 'The process of a liquid turning into a gas is called:',
        yourAnswer: 'Condensation',
        correctAnswer: 'Evaporation',
        explanation: 'Evaporation is when a liquid changes into a gas. Condensation is the reverse.',
        date: now.subtract(const Duration(days: 2)),
      ),
      Mistake(
        id: 'm3',
        subject: 'Science',
        chapter: 'States of Matter',
        topic: 'States of matter',
        question: 'Which state of matter spreads to fill its container completely?',
        yourAnswer: 'Liquid',
        correctAnswer: 'Gas',
        explanation: 'A gas expands to fill the entire space of its container.',
        date: now.subtract(const Duration(days: 2)),
      ),
      Mistake(
        id: 'm4',
        subject: 'English',
        chapter: 'Reading Comprehension',
        topic: 'Inference',
        question: 'When you make an inference, you:',
        yourAnswer: 'Copy the text exactly',
        correctAnswer: 'Use clues and what you know to figure something out',
        explanation: 'An inference combines clues from the text with your own knowledge.',
        date: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<StudyTask> initialStudyPlan() {
    return const [
      StudyTask(
        id: 't1',
        title: 'Revise States of Matter notes',
        subject: 'Science',
        chapter: 'States of Matter',
        minutes: 20,
        reason: 'Weak area: 2 recent mistakes',
      ),
      StudyTask(
        id: 't2',
        title: 'Practice Geometry area questions',
        subject: 'Mathematics',
        chapter: 'Geometry',
        minutes: 25,
        reason: 'Weak area: area calculations',
      ),
      StudyTask(
        id: 't3',
        title: 'Read a short passage and make 2 inferences',
        subject: 'English',
        chapter: 'Reading Comprehension',
        minutes: 15,
        reason: 'Weak area: inference',
      ),
      StudyTask(
        id: 't4',
        title: 'Algebra quick quiz (5 questions)',
        subject: 'Mathematics',
        chapter: 'Algebra Basics',
        minutes: 15,
        reason: 'Keep your strength sharp',
        isDone: true,
      ),
    ];
  }

  static List<MockTest> mockTests() {
    return [
      MockTest(
        id: 'mock1',
        title: 'Math Quick Mock',
        subject: 'Mathematics',
        durationMinutes: 5,
        questions: [
          ...questionsByChapter['math_algebra']!.take(3),
          ...questionsByChapter['math_geometry']!.take(2),
        ],
      ),
      MockTest(
        id: 'mock2',
        title: 'Science Practice Test',
        subject: 'Science',
        durationMinutes: 5,
        questions: [
          ...questionsByChapter['sci_plants']!.take(2),
          ...questionsByChapter['sci_matter']!.take(2),
          ...questionsByChapter['sci_force']!.take(1),
        ],
      ),
      MockTest(
        id: 'mock3',
        title: 'English Skills Check',
        subject: 'English',
        durationMinutes: 4,
        questions: [
          ...questionsByChapter['eng_grammar']!.take(2),
          ...questionsByChapter['eng_comprehension']!.take(2),
        ],
      ),
    ];
  }

  static Chapter? chapterById(String id) {
    for (final s in subjects) {
      for (final c in s.chapters) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  static Subject? subjectById(String id) {
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  static Subject? subjectByName(String name) {
    for (final s in subjects) {
      if (s.name == name) return s;
    }
    return null;
  }
}
