import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'quiz_screen.dart';
import 'mock_test_screen.dart';
import 'mistakes_screen.dart';
import 'study_plan_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late List<RevisionReminder> _reminders;
  late List<Mistake> _mistakes;
  late List<StudyTask> _plan;

  @override
  void initState() {
    super.initState();
    _reminders = AppData.initialReminders();
    _mistakes = AppData.initialMistakes();
    _plan = AppData.initialStudyPlan();
  }

  void _toggleReminder(String id) {
    setState(() {
      _reminders = _reminders
          .map((r) => r.id == id ? r.copyWith(isDone: !r.isDone) : r)
          .toList();
    });
  }

  void _addReminder(RevisionReminder reminder) {
    setState(() {
      _reminders = [reminder, ..._reminders];
    });
  }

  void _toggleTask(String id) {
    setState(() {
      _plan = _plan.map((t) => t.id == id ? t.copyWith(isDone: !t.isDone) : t).toList();
    });
  }

  void _recordMistakes(List<Mistake> newMistakes) {
    if (newMistakes.isEmpty) return;
    setState(() {
      _mistakes = [...newMistakes, ..._mistakes];
    });
  }

  void _goToTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        reminders: _reminders,
        mistakes: _mistakes,
        plan: _plan,
        onToggleReminder: _toggleReminder,
        onAddReminder: _addReminder,
        onNavigate: _goToTab,
      ),
      QuizScreen(onMistakes: _recordMistakes),
      MockTestScreen(onMistakes: _recordMistakes),
      MistakesScreen(mistakes: _mistakes),
      StudyPlanScreen(plan: _plan, mistakes: _mistakes, onToggle: _toggleTask),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded),
            label: 'Mock Test',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Mistakes',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined),
            selectedIcon: Icon(Icons.track_changes_rounded),
            label: 'Plan',
          ),
        ],
      ),
    );
  }
}
