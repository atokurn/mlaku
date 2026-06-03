# Mlaku Moova-Style Work Planner Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build Mlaku into an Android-first workday wellness planner that combines Moova-style movement reminders with project management and focus tracking for people working in front of a computer.

**Architecture:** Keep the Flutter app modular by separating presentation screens, domain models, services, and persistence. Start with local-first behavior and Android scheduled notifications, then layer in richer integrations such as Health Connect, cloud sync, billing, and analytics after the core loop works reliably.

**Tech Stack:** Flutter 3.41.9, Dart 3.11.5, Material 3, Android target, `flutter_local_notifications`, `timezone`, `permission_handler`, Drift/SQLite, `shared_preferences` for first-run flags only, `flutter_test`.

---

## Product Direction

Mlaku is a workday planner for computer workers. It helps users plan projects and tasks, run focused work sessions, remember what they accomplished, and take movement breaks before stiffness or burnout builds up.

Mlaku should not copy Moova assets, code, package names, media, exact UI, or proprietary content. Moova is used only as a feature reference. Mlaku's differentiation is project planning plus work-progress tracking.

## Target Platform

- Primary target: Android.
- Secondary targets can remain runnable if easy, but Android behavior wins when tradeoffs arise.
- Reminder behavior must work when the app is backgrounded or terminated.
- Reminder behavior must survive normal app restarts; boot-reschedule support should be implemented before V1 is considered complete.

## Target User

- Office workers, freelancers, developers, designers, students, operators, and other people who sit at a computer for long periods.
- They need to plan work, track progress, avoid losing time, and remember to move.

## Existing Code Context

Current app path: `mlaku-apps/`

Existing relevant files:

- `mlaku-apps/pubspec.yaml`
- `mlaku-apps/lib/main.dart`
- `mlaku-apps/lib/screens/home_screen.dart`
- `mlaku-apps/lib/screens/settings_screen.dart`
- `mlaku-apps/lib/models/work_task.dart`
- `mlaku-apps/lib/models/work_settings.dart`
- `mlaku-apps/lib/services/schedule_service.dart`
- `mlaku-apps/lib/services/storage_service.dart`
- `mlaku-apps/lib/theme/app_theme.dart`
- `mlaku-apps/test/schedule_service_test.dart`

Current app is a small MVP called `Freelancer Time Guard`. It has task list, focus/break timer, work settings, shared preferences persistence, and a schedule summary service. This is the seed to evolve, not final architecture.

---

## Milestones

### Milestone 1: Baseline And Rebrand

App runs on Android, app identity is Mlaku, and existing timer/task functionality is preserved.

### Milestone 2: Navigation And Work Planning

App has tabs for Today, Projects, Move, Progress, and Settings. Users can create projects and plan tasks by date.

### Milestone 3: Movement System

App has local exercise catalog, movement timer, and movement session history.

### Milestone 4: Android Reminder System

App schedules movement reminders that work outside the app and can be rescheduled after app startup/settings changes.

### Milestone 5: Progress And Reliability

App summarizes work progress, focus time, break compliance, and validates notification behavior on Android.

---

## Data Model Target

### Project

Fields:

- `id`: String
- `name`: String
- `description`: String
- `color`: int
- `status`: enum `active`, `paused`, `done`, `archived`
- `dueDate`: DateTime?
- `createdAt`: DateTime
- `updatedAt`: DateTime

### WorkTask

Fields:

- `id`: String
- `projectId`: String?
- `title`: String
- `description`: String
- `plannedDate`: DateTime?
- `dueDate`: DateTime?
- `estimatedMinutes`: int
- `actualMinutes`: int
- `priority`: enum `low`, `medium`, `high`
- `status`: enum `backlog`, `planned`, `inProgress`, `blocked`, `done`
- `createdAt`: DateTime
- `updatedAt`: DateTime
- `completedAt`: DateTime?

### FocusSession

Fields:

- `id`: String
- `taskId`: String?
- `projectId`: String?
- `startedAt`: DateTime
- `endedAt`: DateTime?
- `plannedMinutes`: int
- `actualMinutes`: int
- `status`: enum `running`, `completed`, `cancelled`

### MovementPlan

Fields:

- `id`: String
- `workStartHour`: int
- `workEndHour`: int
- `focusMinutes`: int
- `shortBreakMinutes`: int
- `longBreakMinutes`: int
- `breakIntervalMinutes`: int
- `cyclesBeforeLongBreak`: int
- `dailyMovementGoal`: int
- `reminderEnabled`: bool
- `activeWeekdays`: List<int>
- `preferredBodyAreas`: List<String>

### StretchExercise

Fields:

- `id`: String
- `title`: String
- `bodyArea`: enum/string
- `durationSeconds`: int
- `difficulty`: enum `easy`, `medium`
- `deskFriendly`: bool
- `instructions`: List<String>
- `benefits`: List<String>

### MovementSession

Fields:

- `id`: String
- `exerciseId`: String
- `startedAt`: DateTime
- `completedAt`: DateTime?
- `durationSeconds`: int
- `status`: enum `completed`, `skipped`, `snoozed`

### ReminderState

Fields:

- `id`: String
- `nextReminderAt`: DateTime?
- `lastReminderAt`: DateTime?
- `snoozedUntil`: DateTime?
- `enabled`: bool

---

## Android Reminder Requirements

Reminder V1 must satisfy these behaviors:

- Show movement reminders during configured work hours.
- Do not show reminders outside work hours.
- Work while app is backgrounded.
- Work after app is swiped away/terminated where Android allows scheduled notifications.
- Reschedule reminders when settings change.
- Persist `nextReminderAt` so the UI can explain what is scheduled.
- Ask notification permission on Android 13+.
- Provide clear fallback UI if notification permission is denied.

Android config to verify when implementing notifications:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

Start with scheduled local notifications. Add exact alarm only if testing shows scheduled reminders are too unreliable for the target device behavior.

---

## Implementation Tasks

### Task 1: Establish Baseline

**Files:**

- Read: `mlaku-apps/pubspec.yaml`
- Read: `mlaku-apps/lib/main.dart`
- Read: `mlaku-apps/test/schedule_service_test.dart`

**Step 1: Install dependencies**

Run:

```bash
cd /Volumes/ScutiEX/ScutiEX/antigravity/mlaku/mlaku-apps
flutter pub get
```

Expected: command succeeds and creates `pubspec.lock` plus `.dart_tool/package_config.json`.

**Step 2: Run tests**

Run:

```bash
flutter test
```

Expected: existing schedule service tests pass.

**Step 3: Run analyzer**

Run:

```bash
flutter analyze
```

Expected: no analyzer errors. Fix only blocking issues, avoid broad cleanup.

**Step 4: Run app on Android**

Run:

```bash
flutter devices
flutter run -d <android-device-id>
```

Expected: app launches on Android. If no Android device exists, document that Android runtime validation is blocked and use Chrome/macOS only as temporary smoke test.

**Step 5: Commit**

Commit only if this repo is initialized and user requested commits. Otherwise skip commit.

---

### Task 2: Rebrand App To Mlaku

**Files:**

- Modify: `mlaku-apps/lib/main.dart`
- Modify: `mlaku-apps/lib/screens/home_screen.dart`
- Modify: `mlaku-apps/lib/services/storage_service.dart`
- Modify: `mlaku-apps/README.md`
- Optional Modify: Android app label files under `mlaku-apps/android/` if Android project exists.

**Step 1: Write or update smoke expectation**

If widget tests exist, add a test that checks app title/copy. If no widget test exists, defer widget test until app shell exists.

**Step 2: Rename MaterialApp title**

In `mlaku-apps/lib/main.dart`, change:

```dart
title: 'Freelancer Time Guard',
```

to:

```dart
title: 'Mlaku',
```

**Step 3: Update visible copy**

In `mlaku-apps/lib/screens/home_screen.dart`, replace freelancer-specific copy with workday wellness copy.

Use examples:

- `Mlaku`
- `Rencana kerja dan jeda gerak hari ini`
- `Kerja boleh fokus, badan tetap harus diajak bergerak.`
- `Tambah task`
- `Mode fokus`
- `Waktunya gerak sebentar`

**Step 4: Update seed tasks**

In `mlaku-apps/lib/services/storage_service.dart`, update `_seedTasks` to computer-worker tasks:

```dart
WorkTask(
  id: 'seed-1',
  title: 'Rencanakan 3 prioritas kerja hari ini',
  estimatedMinutes: 20,
  createdAt: DateTime.now(),
),
WorkTask(
  id: 'seed-2',
  title: 'Kerjakan sesi fokus pertama',
  estimatedMinutes: 50,
  createdAt: DateTime.now(),
),
WorkTask(
  id: 'seed-3',
  title: 'Ambil jeda gerak 2 menit',
  estimatedMinutes: 2,
  createdAt: DateTime.now(),
),
```

**Step 5: Update README**

Explain Mlaku's purpose and run commands using actual path `mlaku-apps`.

**Step 6: Validate**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 3: Add App Shell With Bottom Navigation

**Files:**

- Create: `mlaku-apps/lib/screens/app_shell.dart`
- Create: `mlaku-apps/lib/screens/today_screen.dart`
- Create: `mlaku-apps/lib/screens/projects_screen.dart`
- Create: `mlaku-apps/lib/screens/move_screen.dart`
- Create: `mlaku-apps/lib/screens/progress_screen.dart`
- Modify: `mlaku-apps/lib/main.dart`
- Modify: `mlaku-apps/lib/screens/home_screen.dart` or migrate content into `today_screen.dart`

**Step 1: Create placeholder screens**

Create placeholder widgets for `ProjectsScreen`, `MoveScreen`, and `ProgressScreen` with simple `Scaffold` or tab body widgets.

**Step 2: Create TodayScreen**

Move current `HomeScreen` behavior into `TodayScreen`, or rename `HomeScreen` to `TodayScreen` with minimal diff.

**Step 3: Create AppShell**

Implement `NavigationBar` with five destinations:

```dart
NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Today')
NavigationDestination(icon: Icon(Icons.folder_copy_outlined), label: 'Projects')
NavigationDestination(icon: Icon(Icons.self_improvement_outlined), label: 'Move')
NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Progress')
NavigationDestination(icon: Icon(Icons.tune_outlined), label: 'Settings')
```

**Step 4: Point MaterialApp to AppShell**

In `mlaku-apps/lib/main.dart`, set:

```dart
home: const AppShell(),
```

**Step 5: Validate navigation manually**

Run app and tap all tabs.

**Step 6: Validate tests and analyzer**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 4: Add Project Domain Model

**Files:**

- Create: `mlaku-apps/lib/models/project.dart`
- Modify: `mlaku-apps/lib/models/work_task.dart`
- Test: `mlaku-apps/test/project_model_test.dart`
- Test: `mlaku-apps/test/work_task_model_test.dart`

**Step 1: Write failing project serialization test**

Create `mlaku-apps/test/project_model_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/project.dart';

void main() {
  test('serializes and deserializes project', () {
    final now = DateTime(2026, 5, 12);
    final project = Project(
      id: 'p1',
      name: 'Website redesign',
      description: 'Landing page refresh',
      color: 0xFF4CAF50,
      status: ProjectStatus.active,
      dueDate: DateTime(2026, 5, 20),
      createdAt: now,
      updatedAt: now,
    );

    final decoded = Project.fromJson(project.toJson());

    expect(decoded.id, 'p1');
    expect(decoded.name, 'Website redesign');
    expect(decoded.status, ProjectStatus.active);
    expect(decoded.dueDate, DateTime(2026, 5, 20));
  });
}
```

Run:

```bash
flutter test test/project_model_test.dart
```

Expected: fail because `Project` does not exist.

**Step 2: Implement Project**

Create `mlaku-apps/lib/models/project.dart` with enum, fields, `copyWith`, `toJson`, and `fromJson`.

**Step 3: Run project model test**

Run:

```bash
flutter test test/project_model_test.dart
```

Expected: pass.

**Step 4: Extend WorkTask**

Add fields to `WorkTask`:

- `projectId`
- `description`
- `plannedDate`
- `dueDate`
- `actualMinutes`
- `priority`
- `updatedAt`
- `completedAt`

Keep backward-compatible defaults in `fromJson` because existing shared preference data may exist.

**Step 5: Write WorkTask serialization test**

Create `mlaku-apps/test/work_task_model_test.dart` and verify old minimal JSON still decodes.

**Step 6: Run full validation**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 5: Add Project And Task Repositories

**Files:**

- Create: `mlaku-apps/lib/services/project_repository.dart`
- Create: `mlaku-apps/lib/services/task_repository.dart`
- Modify: `mlaku-apps/lib/services/storage_service.dart`
- Test: `mlaku-apps/test/project_repository_test.dart`
- Test: `mlaku-apps/test/task_repository_test.dart`

**Step 1: Choose persistence strategy for this task**

For the smallest safe step, keep `SharedPreferences` for repositories first. Migrate to Drift in a later task after the domain model stabilizes.

**Step 2: Write failing ProjectRepository test**

Use `SharedPreferences.setMockInitialValues({});` and verify save/load projects.

**Step 3: Implement ProjectRepository**

Store JSON list under key `projects`.

**Step 4: Write failing TaskRepository test**

Verify load/save tasks and filter by `plannedDate`.

**Step 5: Implement TaskRepository**

Store JSON list under key `tasks_v2` to avoid corrupting existing `tasks` data until migration is explicit.

**Step 6: Validate**

Run:

```bash
flutter test test/project_repository_test.dart test/task_repository_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 6: Build Projects Screen

**Files:**

- Modify: `mlaku-apps/lib/screens/projects_screen.dart`
- Create: `mlaku-apps/lib/screens/project_detail_screen.dart`
- Create: `mlaku-apps/lib/widgets/project_card.dart`
- Create: `mlaku-apps/lib/widgets/task_form_sheet.dart`
- Create: `mlaku-apps/lib/widgets/project_form_sheet.dart`

**Step 1: Display project list**

Load projects from `ProjectRepository`. Show empty state if none exist.

**Step 2: Add project creation**

Add FAB in `ProjectsScreen` to open `ProjectFormSheet`.

**Step 3: Add project detail**

Navigate to `ProjectDetailScreen` when tapping a project.

**Step 4: Show project tasks**

In `ProjectDetailScreen`, load tasks matching `projectId`.

**Step 5: Add task creation in project**

Open `TaskFormSheet` and create a task linked to selected project.

**Step 6: Validate manually**

Run app, create project, create task, close and reopen app, verify data remains.

**Step 7: Validate commands**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 7: Add Planning Views For Today, Tomorrow, And Upcoming

**Files:**

- Modify: `mlaku-apps/lib/screens/today_screen.dart`
- Create: `mlaku-apps/lib/services/planning_service.dart`
- Test: `mlaku-apps/test/planning_service_test.dart`

**Step 1: Write failing PlanningService test**

Test grouping tasks by planned date: today, tomorrow, upcoming, backlog.

**Step 2: Implement PlanningService**

Implement date-only comparison helpers and grouping summary.

**Step 3: Update TodayScreen**

Show only today's planned tasks in the main list.

**Step 4: Add quick move actions**

Allow moving a task to tomorrow from Today screen.

**Step 5: Validate**

Run:

```bash
flutter test test/planning_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 8: Add Focus Sessions Linked To Tasks

**Files:**

- Create: `mlaku-apps/lib/models/focus_session.dart`
- Create: `mlaku-apps/lib/services/focus_session_repository.dart`
- Create: `mlaku-apps/lib/services/focus_service.dart`
- Modify: `mlaku-apps/lib/screens/today_screen.dart`
- Test: `mlaku-apps/test/focus_service_test.dart`

**Step 1: Write failing FocusService test**

Test that a completed focus session calculates actual minutes and can be attached to a task.

**Step 2: Implement FocusSession model**

Add enum `FocusSessionStatus` and JSON serialization.

**Step 3: Implement FocusService**

Add methods:

- `startSession`
- `completeSession`
- `elapsedMinutes`

**Step 4: Persist sessions**

Implement repository using local JSON storage.

**Step 5: Link timer to selected task**

Allow Today timer to start against a task.

**Step 6: Validate**

Run:

```bash
flutter test test/focus_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 9: Add Exercise Catalog

**Files:**

- Create: `mlaku-apps/lib/models/stretch_exercise.dart`
- Create: `mlaku-apps/lib/services/exercise_catalog_service.dart`
- Modify: `mlaku-apps/lib/screens/move_screen.dart`
- Create: `mlaku-apps/lib/widgets/exercise_card.dart`
- Test: `mlaku-apps/test/exercise_catalog_service_test.dart`

**Step 1: Write failing catalog test**

Verify catalog has at least 10 exercises, all IDs are unique, and all durations are positive.

**Step 2: Implement StretchExercise model**

Add fields from the data model section.

**Step 3: Implement ExerciseCatalogService**

Seed these exercises:

- Neck side stretch
- Shoulder roll
- Wrist flexor stretch
- Wrist extensor stretch
- Seated spinal twist
- Standing back extension
- Hip flexor reset
- Eye 20-20-20 break
- Breathing reset
- Walk around

**Step 4: Build MoveScreen list**

Show exercise cards grouped or filtered by body area.

**Step 5: Validate**

Run:

```bash
flutter test test/exercise_catalog_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 10: Add Exercise Detail And Movement Timer

**Files:**

- Create: `mlaku-apps/lib/screens/exercise_detail_screen.dart`
- Create: `mlaku-apps/lib/models/movement_session.dart`
- Create: `mlaku-apps/lib/services/movement_session_repository.dart`
- Create: `mlaku-apps/lib/services/movement_service.dart`
- Test: `mlaku-apps/test/movement_service_test.dart`

**Step 1: Write failing MovementService test**

Test completing an exercise creates a completed movement session.

**Step 2: Implement MovementSession model**

Add JSON serialization and enum status.

**Step 3: Implement MovementService**

Add methods to start, complete, skip, and snooze movement sessions.

**Step 4: Build ExerciseDetailScreen**

Show title, duration, benefits, instructions, and start button.

**Step 5: Add timer UI**

Start countdown and save completed session when done.

**Step 6: Validate manually**

Open Move tab, start an exercise, complete it, verify progress storage.

**Step 7: Validate commands**

Run:

```bash
flutter test test/movement_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 11: Add Movement Plan Settings

**Files:**

- Create: `mlaku-apps/lib/models/movement_plan.dart`
- Create: `mlaku-apps/lib/services/movement_plan_repository.dart`
- Modify: `mlaku-apps/lib/screens/settings_screen.dart`
- Test: `mlaku-apps/test/movement_plan_test.dart`

**Step 1: Write failing MovementPlan test**

Verify defaults, serialization, and `dailyWorkMinutes` calculation.

**Step 2: Implement MovementPlan**

Use defaults:

- workStartHour: 9
- workEndHour: 17
- focusMinutes: 50
- shortBreakMinutes: 5
- longBreakMinutes: 20
- breakIntervalMinutes: 50
- cyclesBeforeLongBreak: 4
- dailyMovementGoal: 6
- reminderEnabled: true

**Step 3: Implement repository**

Persist movement plan under `movement_plan`.

**Step 4: Update SettingsScreen**

Show settings for work hours, focus minutes, break interval, break durations, daily goal, and reminder enabled.

**Step 5: Validate**

Run:

```bash
flutter test test/movement_plan_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 12: Add Progress Service And Screen

**Files:**

- Create: `mlaku-apps/lib/services/progress_service.dart`
- Modify: `mlaku-apps/lib/screens/progress_screen.dart`
- Create: `mlaku-apps/lib/widgets/progress_metric_card.dart`
- Test: `mlaku-apps/test/progress_service_test.dart`

**Step 1: Write failing ProgressService test**

Test daily summary includes planned tasks, completed tasks, focus minutes, movement sessions, and balance score.

**Step 2: Implement ProgressService**

Add method:

```dart
DailyProgressSummary summarizeDay({
  required DateTime date,
  required List<WorkTask> tasks,
  required List<FocusSession> focusSessions,
  required List<MovementSession> movementSessions,
  required MovementPlan plan,
})
```

**Step 3: Build ProgressScreen**

Show cards:

- Tasks done
- Focus time
- Breaks taken
- Movement minutes
- Balance score

**Step 4: Validate**

Run:

```bash
flutter test test/progress_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 13: Add Onboarding

**Files:**

- Create: `mlaku-apps/lib/screens/onboarding_screen.dart`
- Create: `mlaku-apps/lib/services/onboarding_service.dart`
- Modify: `mlaku-apps/lib/main.dart`
- Modify: `mlaku-apps/lib/screens/app_shell.dart`
- Test: `mlaku-apps/test/onboarding_service_test.dart`

**Step 1: Write failing OnboardingService test**

Verify first run returns false for completed onboarding and can be marked complete.

**Step 2: Implement OnboardingService**

Store flag `has_completed_onboarding` in `SharedPreferences`.

**Step 3: Build onboarding flow**

Screens:

- Welcome
- Work schedule
- Break interval
- Body areas
- Notification permission explanation

**Step 4: Gate app startup**

If onboarding is incomplete, show `OnboardingScreen`. Otherwise show `AppShell`.

**Step 5: Validate manually**

Fresh install or clear app data, open app, complete onboarding, verify app shell opens.

**Step 6: Validate commands**

Run:

```bash
flutter test test/onboarding_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 14: Add Notification Dependencies And Initialization

**Files:**

- Modify: `mlaku-apps/pubspec.yaml`
- Create: `mlaku-apps/lib/services/notification_service.dart`
- Modify: `mlaku-apps/lib/main.dart`
- Modify: Android manifest files under `mlaku-apps/android/app/src/main/AndroidManifest.xml` if Android project exists.

**Step 1: Add dependencies**

Add:

```yaml
flutter_local_notifications: ^19.0.0
timezone: ^0.10.0
permission_handler: ^11.3.1
```

Use latest compatible versions if dependency resolution requires changes.

**Step 2: Run pub get**

Run:

```bash
flutter pub get
```

Expected: succeeds.

**Step 3: Create NotificationService init**

Implement initialization and Android notification channel `movement_reminders`.

**Step 4: Initialize in main**

Call notification init after `WidgetsFlutterBinding.ensureInitialized()`.

**Step 5: Add Android permissions**

Add notification and boot permissions to Android manifest where appropriate.

**Step 6: Validate compile**

Run:

```bash
flutter analyze
flutter test
```

Expected: pass.

---

### Task 15: Add Reminder Scheduling Logic

**Files:**

- Create: `mlaku-apps/lib/models/reminder_state.dart`
- Create: `mlaku-apps/lib/services/reminder_service.dart`
- Modify: `mlaku-apps/lib/services/notification_service.dart`
- Test: `mlaku-apps/test/reminder_service_test.dart`

**Step 1: Write failing reminder tests**

Test cases:

- next reminder is inside work hours
- no reminder is scheduled outside active weekdays
- snooze moves next reminder forward
- disabled plan returns no next reminder

**Step 2: Implement ReminderState**

Add JSON serialization and fields from data model.

**Step 3: Implement ReminderService**

Add pure calculation methods first. Do not call plugin inside pure service tests.

**Step 4: Connect NotificationService**

Add `scheduleMovementReminder(DateTime scheduledAt)` and `cancelMovementReminders()`.

**Step 5: Validate tests**

Run:

```bash
flutter test test/reminder_service_test.dart
flutter test
flutter analyze
```

Expected: pass.

---

### Task 16: Connect Reminders To Settings And Onboarding

**Files:**

- Modify: `mlaku-apps/lib/screens/onboarding_screen.dart`
- Modify: `mlaku-apps/lib/screens/settings_screen.dart`
- Modify: `mlaku-apps/lib/services/reminder_service.dart`
- Modify: `mlaku-apps/lib/services/notification_service.dart`

**Step 1: Request notification permission in onboarding**

Show explanation first, then request permission.

**Step 2: Schedule after onboarding completion**

After movement plan is saved, calculate and schedule next reminder.

**Step 3: Reschedule after settings change**

When reminder settings change, cancel old reminders and schedule next one.

**Step 4: Show permission status in Settings**

If permission denied, show warning and button to open Android app settings.

**Step 5: Validate manually on Android**

Install app, grant permission, set short interval, background app, wait for notification.

**Step 6: Validate commands**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 17: Add Notification Tap Handling

**Files:**

- Modify: `mlaku-apps/lib/services/notification_service.dart`
- Modify: `mlaku-apps/lib/screens/app_shell.dart`
- Modify: `mlaku-apps/lib/screens/today_screen.dart`

**Step 1: Define payload format**

Use payloads like:

```text
movement_reminder
```

**Step 2: Handle notification response**

When tapped, navigate to `Today` or `Move` tab.

**Step 3: Show recommended exercise card**

If app opened from notification, show movement prompt at top of Today screen.

**Step 4: Validate manually**

Tap notification and verify app opens to correct screen.

**Step 5: Validate commands**

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

---

### Task 18: Add Android Terminated-State Reliability Pass

**Files:**

- Modify: `mlaku-apps/android/app/src/main/AndroidManifest.xml`
- Modify: `mlaku-apps/lib/services/notification_service.dart`
- Modify: `mlaku-apps/lib/services/reminder_service.dart`
- Create: `mlaku-apps/docs/android-reminder-validation.md` or update this plan with findings.

**Step 1: Validate background state**

Run app on Android, schedule reminder, press home, wait.

Expected: notification appears.

**Step 2: Validate terminated state**

Run app, schedule reminder, swipe app away, wait.

Expected: notification appears if Android/device allows scheduled notification delivery.

**Step 3: Validate reboot behavior**

Schedule reminder, reboot emulator/device, wait or open app.

Expected: app reschedules reminders on startup at minimum. Full boot receiver support is preferred before V1 release.

**Step 4: Document device behavior**

Record Android version, emulator/device model, permission state, battery optimization state, and result.

**Step 5: Decide if native Kotlin receiver is required**

If reminders are not reliable enough, plan a native Android `AlarmManager` plus `BroadcastReceiver` implementation.

---

### Task 19: Improve Storage With Drift/SQLite

**Files:**

- Modify: `mlaku-apps/pubspec.yaml`
- Create: `mlaku-apps/lib/data/app_database.dart`
- Create: `mlaku-apps/lib/data/tables/projects_table.dart`
- Create: `mlaku-apps/lib/data/tables/tasks_table.dart`
- Create: `mlaku-apps/lib/data/tables/focus_sessions_table.dart`
- Create: `mlaku-apps/lib/data/tables/movement_sessions_table.dart`
- Modify repositories to use Drift.

**Step 1: Add Drift dependencies**

Add:

```yaml
drift: ^2.20.0
sqlite3_flutter_libs: ^0.5.24
path_provider: ^2.1.4
path: ^1.9.0
```

Add dev dependencies:

```yaml
drift_dev: ^2.20.0
build_runner: ^2.4.12
```

Use latest compatible versions if needed.

**Step 2: Create database schema**

Define typed tables for projects, tasks, focus sessions, movement sessions.

**Step 3: Generate code**

Run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: generated files created.

**Step 4: Migrate repositories**

Change repositories from SharedPreferences JSON to Drift queries.

**Step 5: Validate tests**

Use in-memory database for repository tests.

Run:

```bash
flutter test
flutter analyze
```

Expected: pass.

**Note:** This task can be deferred until after V1 prototype if speed is more important than data robustness.

---

## Manual Android QA Checklist

- Fresh install opens onboarding.
- Onboarding saves work schedule and break interval.
- Notification permission can be granted.
- App opens Today after onboarding.
- User can create project.
- User can create task under project.
- User can plan task for today.
- User can start focus session from task.
- Focus session updates progress.
- User can open Move tab.
- User can start and complete movement exercise.
- Completed movement updates progress.
- Reminder appears while app is backgrounded.
- Reminder appears after app is swiped away, where Android permits.
- Reminder does not appear outside work hours.
- Settings can disable reminders.
- Settings can change interval and reschedule reminder.
- Data persists after force close and reopen.

---

## Future Moova-Level Extensions

Add only after the local Android-first core is stable:

- Health Connect / Google Fit step and activity integration.
- Firebase Auth.
- Firestore sync.
- Firebase Cloud Messaging.
- RevenueCat subscription.
- Analytics with privacy controls.
- Deep links.
- Exercise illustrations, animations, or videos.
- AI daily work planning.
- Team/workplace wellness mode.

---

## Execution Guidance

- Keep each task small.
- Run tests after every behavior change.
- Run `flutter analyze` after each milestone.
- Prefer minimal changes to existing working code.
- Do not implement cloud, billing, or analytics before local flow is stable.
- Do not copy Moova assets, code, or exact proprietary exercise media.
- For reminder reliability, test on real Android hardware before claiming completion.
