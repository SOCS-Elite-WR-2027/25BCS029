# ExamBuddy – Implementation Plan

This document is the step-by-step implementation plan for the **ExamBuddy** Flutter application (mobile/web). It is a planning document only (no application code).

## 1. Project Structure

### 1.1 Repository layout
- Keep the Flutter app inside `Source-Code/` (working folder). The app runs from this directory.
- Store captured UI screenshots in `Source-Code/assets/screenshots/` using sequential names (`01-dashboard.png`, `02-quiz.png`, `03-mock-test.png`, `04-results.png`).
- Keep planning/docs at the project root (`IMPLEMENTATION_PLAN.md`, changelog as required by workflow).

### 1.2 Flutter app structure (inside `Source-Code/`)
- `lib/main.dart` – app entry point, `MaterialApp`, theme wiring, root shell.
- `lib/theme/` – centralized theme (colors, typography, component styles) for a consistent student-friendly look.
- `lib/models/` – plain data models (Subject, Chapter, Question, RevisionReminder, MockTest, Mistake, StudyTask/StudyPlan).
- `lib/data/` – seed/sample data and repository interfaces (initially in-memory; later backed by local storage).
- `lib/services/` – business logic/services:
  - `storage_service` (local persistence abstraction)
  - `quiz_service` (scoring, answer evaluation)
  - `reminder_service` (spaced-repetition scheduling)
  - `study_plan_service` (weak-area analysis -> plan generation)
- `lib/screens/` – feature screens (dashboard, quiz, mock test, mistakes, study plan) and a home shell with bottom navigation.
- `lib/widgets/` – reusable UI components (section cards, progress ring/bars, option tiles, stat tiles, empty states).
- `assets/` – screenshots and any static assets (icons/illustrations) declared in `pubspec.yaml`.
- `test/` – unit/widget tests.

### 1.3 Setup steps
1. Confirm Flutter/Dart SDK is installed and on PATH (`flutter --version`).
2. From `Source-Code/`, generate platform scaffolding if missing (`flutter create .`) after confirming no unwanted overwrites.
3. Run `flutter pub get` to install dependencies.
4. Configure `pubspec.yaml` (app metadata, dependencies, assets).
5. Add `analysis_options.yaml` lint rules and a `.gitignore` that excludes build outputs and `android/local.properties`.
6. Verify the app launches with `flutter run -d chrome --web-port=8080`.

### 1.4 Architecture & state management
- Start with simple, explicit state (e.g., `StatefulWidget` + lifted state in a home shell) for the MVP.
- Keep data models immutable where practical and pass data via constructors/callbacks.
- Isolate persistence behind a storage service so screens do not depend on a specific database.
- If complexity grows, migrate to a scoped state solution (e.g., Provider/Riverpod) without changing screen contracts.

## 2. Dashboard UI

### 2.1 Goals
- Give students a friendly “home” that shows progress, what to study next, and quick access to key actions.

### 2.2 Step-by-step implementation
1. **App shell & navigation**
   - Create a home shell with bottom navigation tabs: Home, Quiz, Mock Test, Mistakes, Plan.
   - Use an `IndexedStack` (or equivalent) to preserve screen state when switching tabs.
2. **Welcome header**
   - Display a personalized greeting (“Good day, <student name>”) with a short motivational subtitle.
   - Include a simple avatar/icon for a friendly feel.
3. **Daily study progress card**
   - Show overall progress (progress ring/percentage) computed from subject/chapter completion.
   - Show “today” progress (e.g., completed study tasks vs total) with a progress bar.
   - Show a small summary (e.g., number of mistakes to review).
4. **Quick actions**
   - Add tappable cards/buttons for “Take a quiz”, “Mock test”, and “Study plan” that navigate to the relevant tab.
5. **Subjects & chapters section**
   - List available subjects with icons/colors and per-subject progress.
   - Show chapter names under each subject (and/or chapter progress indicators).
   - Keep layout responsive (cards stack on narrow screens, grid/row on wider screens).
6. **Upcoming revision reminders section**
   - Display the next due reminders with subject/chapter/topic and a due label (Today/Tomorrow/Overdue/In N days).
   - Allow marking a reminder as done (checkbox/toggle).
   - Provide an “Add reminder” action (bottom sheet/dialog) to schedule a new revision.
7. **Focus/weak-area hint**
   - Show a small suggestion card highlighting the most-missed chapter/topic with a prompt to revise.
8. **UI/UX polish**
   - Apply consistent spacing, rounded cards, soft colors, and readable typography.
   - Ensure empty states (no reminders/mistakes) are friendly and instructive.
   - Verify accessibility basics: contrast, tap target sizes, scalable text.

## 3. Chapter-wise Quizzes

### 3.1 Goals
- Let students practice by subject/chapter with immediate feedback and scoring.

### 3.2 Step-by-step implementation
1. **Data model & content**
   - Define `Question` (id, chapterId, topic, text, options, correctIndex, explanation).
   - Organize questions by subject -> chapter -> question list in the data layer.
2. **Selection flow**
   - Provide a subject picker (chips/dropdown).
   - Provide a chapter picker filtered by selected subject, showing question count/progress.
3. **Quiz session UI**
   - Display question number/progress and current score.
   - Render the question text and multiple-choice options (A/B/C/D).
   - Allow one selection per question; enable “Check answer” once selected.
4. **Answer evaluation & feedback**
   - On check, indicate correct/incorrect option with clear colors/icons.
   - Show the explanation and the correct answer for incorrect responses.
   - Update score only when an answer is evaluated (prevent double-counting).
5. **Navigation & completion**
   - “Next question” advances through the chapter; final step shows results.
   - Results screen shows score/percentage, a short performance message, and actions: “Try again” / “New chapter”.
6. **Progress & mistake capture**
   - Record attempted questions and update chapter/subject progress.
   - Emit/record incorrect answers as `Mistake` entries (question, chosen answer, correct answer, topic, chapter, timestamp) for Mistake Analysis and Study Plan.
7. **Edge cases**
   - Handle chapters with no questions (friendly empty state).
   - Support restarting a quiz and resetting session state cleanly.

## 4. Spaced-Repetition Reminders

### 4.1 Goals
- Help students revise at increasing intervals so they retain topics longer.

### 4.2 Step-by-step implementation
1. **Reminder model**
   - Define `RevisionReminder` (id, subject, chapter, topic, dueAt, isDone, intervalStep/nextInterval metadata).
2. **Scheduling logic (spaced repetition)**
   - Use a simple interval schedule (e.g., 1 day -> 2 days -> 4 days -> 7 days) for MVP.
   - When a reminder is marked done, schedule the next review by advancing the interval.
   - When a quiz/mock test reveals a weak topic, create or pull-forward a reminder for that topic.
3. **Create/edit reminders**
   - Add-reminder UI: choose subject, enter/choose chapter and topic, pick due time (Today/Tomorrow/In N days/custom date).
   - Validate required fields (topic/chapter) and confirm save.
4. **Reminder list & dashboard integration**
   - Show upcoming reminders sorted by due date; highlight overdue/today.
   - Allow mark-done and (optionally) delete/snooze.
   - Display upcoming reminders on the Dashboard and a full schedule view (section or screen).
5. **Notifications (optional enhancement)**
   - If local notifications are added, schedule/cancel notifications when reminders are created/completed.
   - Handle notification permissions gracefully; keep the in-app reminder list as the source of truth.
6. **Persistence**
   - Save reminders to local storage so they survive app restarts.

## 5. Timed Mock Tests

### 5.1 Goals
- Simulate exam conditions with a fixed-duration test and a clear results summary.

### 5.2 Step-by-step implementation
1. **Mock test model**
   - Define `MockTest` (id, title, subject, durationMinutes, question list).
   - Compose mock tests from chapter questions (mixed topics/chapters) for realistic practice.
2. **Test selection UI**
   - List available mock tests with subject, question count, and duration.
   - “Start” confirms and begins the timed session.
3. **Timer & session state**
   - Initialize remaining time from test duration and start a 1-second countdown.
   - Display timer prominently; change style when time is low (e.g., last 60 seconds).
   - Ensure timer is cancelled/disposed on submit, exit, or widget dispose.
4. **Test-taking UI**
   - Show question navigator (jump to question) and progress (current/total).
   - Allow selecting/changing an answer before submission.
   - Provide Back/Next navigation and a final “Submit test” action (with confirmation).
5. **Submission & scoring**
   - Auto-submit when the timer reaches zero.
   - Calculate score, percentage, and pass/review status.
   - Treat unanswered questions as incorrect (or track separately) and include in review.
6. **Results & review**
   - Show results summary (score, percentage, status).
   - Show an answer review list: user answer, correct answer, and explanation per question.
   - Record mistakes and update study-plan inputs; save the attempt summary to storage.

## 6. Mistake Analysis

### 6.1 Goals
- Make mistakes visible and actionable so students know exactly what to improve.

### 6.2 Step-by-step implementation
1. **Capture mistakes**
   - Create a `Mistake` record whenever a quiz/mock answer is incorrect (or unanswered in mock).
   - Store: subject, chapter, topic, question text, your answer, correct answer, explanation, date/time, source (quiz/mock).
2. **Aggregation**
   - Compute totals (mistakes to review, chapters affected, weak topics).
   - Group mistakes by subject/chapter and count frequency by topic.
3. **Mistake analysis UI**
   - Summary tiles for key counts.
   - “Weak areas to focus on” list with relative bars/percentages by topic.
   - Expandable chapter groups listing each mistake with your answer, correct answer, and explanation.
4. **Actions**
   - Provide a path to act on a mistake (e.g., “Practice this chapter” link to Quiz / add a revision reminder).
   - Optionally allow clearing/reviewed state (with confirmation) while keeping history if needed.
5. **Empty & loading states**
   - Friendly empty state when no mistakes exist.
   - Handle large lists with efficient scrolling (`ListView.builder`).

## 7. Personalized Study Plan

### 7.1 Goals
- Turn weak areas into a simple, doable daily plan.

### 7.2 Step-by-step implementation
1. **Study task model**
   - Define `StudyTask` (id, title, subject, chapter, minutes, reason, isDone, dueDate).
2. **Plan generation rules (MVP)**
   - Identify weak chapters/topics from Mistake Analysis (highest frequency = highest priority).
   - Generate daily targets: prioritize weak-area revision/practice, include one “strength maintenance” task.
   - Assign realistic time estimates (e.g., 15–25 minutes) and a clear reason (“Weak area: 2 recent mistakes”).
   - Refresh/regenerate the plan when new mistakes are recorded or on a new day (with user confirmation if replacing tasks).
3. **Plan UI**
   - Show today’s progress (completed/total tasks and minutes) with a progress bar.
   - List daily study targets with checkboxes to mark completion.
   - Show “Recommended focus” cards derived from weak areas (priority High/Medium).
   - Include a small study tip/spaced-repetition reminder.
4. **Progress tracking**
   - Persist task completion state and completion timestamps.
   - Reflect plan progress on the Dashboard daily-progress card.
5. **Edge cases**
   - If there are no mistakes yet, show a starter plan and a prompt to take a quiz/mock test for personalization.

## 8. Database and Storage

### 8.1 Goals
- Persist progress, reminders, mistakes, and plans locally so data survives restarts and works offline.

### 8.2 Step-by-step implementation
1. **Choose storage approach**
   - MVP: lightweight local key-value storage (e.g., `shared_preferences`) for settings/simple lists, or a local database (e.g., `sqflite`/`drift`/`hive`) for structured data.
   - Recommended for this app: a local relational/no-SQL store that supports querying (mistakes by topic/chapter, reminders by due date).
2. **Define storage schema/entities**
   - Subjects/chapters/questions: bundled seed data (asset/constant) with stable IDs.
   - User progress: chapter completion %, quiz attempts, mock test results.
   - Reminders: dueAt, intervalStep, isDone.
   - Mistakes: question snapshot + user/correct answer + topic/chapter + timestamp.
   - Study plan: tasks per day with completion state.
3. **Repository/service layer**
   - Create a `StorageService` interface (load/save for reminders, mistakes, attempts, plan, progress).
   - Implement local-storage-backed repository; keep screens dependent on the interface.
4. **Data flow**
   - On app start: load persisted state; fall back to seed data/defaults on first run.
   - On user actions (answer submit, reminder toggle/add, task toggle, test submit): update state and persist.
5. **Migration & versioning**
   - Include a simple schema/version key for future migrations.
   - Handle corrupt/missing data safely by resetting to defaults (with a logged/error-safe path).
6. **Privacy & safety**
   - Store data locally only (no secrets). Do not commit generated/local files (`android/local.properties`, build outputs).

## 9. Testing and Final Execution

### 9.1 Automated tests
1. **Unit tests**
   - Quiz scoring/evaluation (correct/incorrect/unanswered).
   - Spaced-repetition scheduler (next due date/interval progression).
   - Mistake aggregation (counts by chapter/topic, weak-area selection).
   - Study plan generator (prioritizes weak areas, produces daily targets).
2. **Widget tests**
   - Dashboard renders welcome, subjects, progress, and reminders.
   - Quiz flow: select option -> check answer -> explanation shown -> score updates.
   - Mock test: timer counts down, submit produces results.
   - Mistake analysis and study plan render empty and populated states.
3. **Static checks**
   - Run `flutter analyze` and fix warnings.
   - Run `dart format .` (or Flutter format) for consistent style.

### 9.2 Manual verification (end-to-end)
1. From `Source-Code/`, run `flutter pub get`.
2. Run the app: `flutter run -d chrome --web-port=8080`.
3. Verify flows:
   - Dashboard shows greeting, subjects/chapters, daily progress, and upcoming reminders; add/toggle a reminder.
   - Quiz: select subject/chapter, answer questions, see correct answer + explanation + final score.
   - Mock test: timer counts down, submit/auto-submit works, results and review display correctly.
   - Mistake analysis: incorrect answers appear with explanations and weak-area summary updates.
   - Study plan: tasks can be checked off, progress updates, recommendations reflect weak areas.
4. Confirm responsive layout on narrow (mobile) and wide (web) widths.

### 9.3 Screenshot capture (required)
1. Run: `flutter run -d chrome --web-port=8080`.
2. Keep Chrome focused and maximized.
3. Capture and save to `Source-Code/assets/screenshots/` with sequential names:
   - `01-dashboard.png`
   - `02-quiz.png`
   - `03-mock-test.png`
   - `04-results.png` (or the relevant results view)
4. Reference each screenshot in the checkpoint changelog entry. If capture fails, record “screenshot not captured” (never fabricate or reuse old screenshots).

### 9.4 Final execution & release readiness
1. Re-run tests/analyze (`flutter test`, `flutter analyze`) and confirm real output.
2. Smoke-test a production web build (`flutter build web`) if time permits.
3. Confirm no secrets or `android/local.properties` are staged/committed; never force-push.
4. Final checkpoint: list changed files, propose commit message, wait for confirmation, then commit via the changelog-builder workflow (primary commit + `docs(changelog)` commit) and push to origin.
