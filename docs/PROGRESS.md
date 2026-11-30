# Progress

The specification is `PROMPT.md`. Decisions are in `docs/DECISIONS.md`. Branch: `build/v1`.

To resume in a new session: "Read PROMPT.md, CLAUDE.md, docs/PROGRESS.md and docs/DECISIONS.md, then continue with the M3 leftovers and the owner's requests below."

## Milestones

- [x] **M0 Foundation** — committed (`M0: Foundation`).
- [x] **M1 Tasks** — committed (`M1: Tasks`).
- [x] **M2 Dates and capture** — committed (`M2: Dates and capture`).
- [~] **M3 Reminders and recurrence** — reminders committed (`M3: Reminders`); recurrence leftovers (plan item 6) still open.
- [ ] M4 Views and data safety
- [ ] M5 Platform depth
- [ ] M6 Rhythm
- [ ] M7 Completeness
- [ ] M8 Release

## Gates (run at every milestone)

```
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test
flutter build windows --debug
flutter build apk --debug
```

Golden images: `flutter test --update-goldens test/golden`, then open the PNG files under `test/goldens/` and compare them with §6 of the brief.

State at the M2 commit: `flutter analyze` clean, 688 tests pass (goldens included), Windows and Android debug builds succeed.

## What M2 delivered

- **Natural-language parser** (`lib/features/quick_add/domain/`): one engine, grammar tables for English, Persian and Danish, app language first and English second. 92, 86 and 80 table cases, including the nine reference cases of §3.2.
- **Recurrence engine** (`lib/features/tasks/domain/recurrence.dart`): RRULE read and write, Gregorian and Jalali expansion, clamp rule, nth and last weekday, count and until, `advanceRecurrence` from due date or from completion.
- **Schedules and actions**: `Schedule` (`tasks/domain/schedule.dart`); `TaskActions.setSchedule`, `rescheduleToToday`, `skipOccurrence`; completing a repeating task records a closed copy and advances the task (one transaction, undoable). Tests: `test/features/tasks/schedule_actions_test.dart`.
- **Date picker** (`lib/features/dates/presentation/date_picker.dart`): quick choices, `MonthGrid` in either calendar with the switch, week numbers in Danish, rows for time, duration and repeat presets. Opened from the detail's Date chip, the schedule menu's "Pick a date", and the composer.
- **Quick add** (`quick_add/presentation/quick_add_editor.dart`, `quick_add/application/quick_add.dart`): live recognition with highlights, tap a highlight to keep it as text, chips (Date, repeat, Priority, List, Tags, overflow for Repeat and Duration), `#`/`@` autocomplete with keyboard, paste-many-lines dialog. The composer (sheet on touch, dialog with a pointer) and the desktop add row share it. Ctrl+N focuses the visible add row (`add_row_registry.dart`).
- **Today** (`lib/features/today/`): weekday, large date, secondary date, the Day Arc with its once-a-day celebration and summary dialog; Overdue with "Reschedule all", today's tasks with leading times, Completed.
- **Upcoming** (`lib/features/upcoming/`): agenda from today, growing as it scrolls, week strip that follows and jumps, thin empty days with add, drag to another day to reschedule.
- Goldens added: `today`, `upcoming`, `quick_add`, `date_picker` (12 variants each). Reviewed: mirroring in Persian, Jalali grid, Danish week numbers, both themes.

## What M3 delivered (reminders)

- Planner `lib/features/reminders/domain/reminder_planner.dart` (pure, 21 table tests incl. Copenhagen DST and Tehran); `TzWallClockZone`/`DeviceZone` in `reminders/data/`.
- Scheduler `reminders/application/reminder_scheduler.dart`: diffs content-hashed ids with `NotificationGateway` (`core/platform/`), debounced on task/reminder/setting changes, resync on language/clock/zone change, sync on resume. `reminderBootProvider` starts it from `EverydayApp`.
- Buttons: `runReminderAction` (main isolate and Android background isolate, `lib/app/notifications_wiring.dart`); daily workmanager job on Android.
- `TaskActions.setReminders`, `snooze`, default reminder on gaining a time. Repository: `reminderCandidates`, `watchReminderInputs`.
- UI: Reminders row in the date picker (`pickScheduleAndReminders`), bell chip in task detail, Reminders chip in the composer, `ReminderEditor` sheet, snooze choices when a notification is opened (`snooze_sheet.dart`, shell listens to `openedReminderProvider`), permission prompt, Settings → Notifications, "Reminders not arriving?" screen (`/settings/reminders`).
- Verified on the qm6 emulator (Android 16) with `tool/reminder_probe_main.dart`: fires with the app gone, Complete and Snooze from the notification, survives a reboot. Windows: `tool/notification_probe.dart` showed a scheduled toast is delivered with the process gone.
- Probe note: the plugin saves its schedule (used after reboot) asynchronously; a process that exits right after scheduling leaves a stale copy. The probe waits 3 s before exiting.
- Not verified: pressing a toast button on Windows (needs a click), and the MSIX toast activator.

## M3: plan (original)

The recurrence engine and recurring completion are done; M3 is mostly reminders.

1. **Reminder planner** (pure Dart, `lib/core/notifications/` or `lib/features/reminders/domain/`): database state plus now → list of (stable id, fire time, payload). Rolling 14-day window, cap 200. Relative and absolute reminders, all-day tasks at `allDayReminderMinutes`, snoozes (`ReminderKind.snooze` rows already exist), daily summary, persistent reminders later (M7). Fire times from wall-clock values in the current zone; a missing minute on a DST change moves forward. Table tests including the Europe/Copenhagen changes and Iran without DST.
2. **Scheduler** that diffs the plan against what the OS has and applies it; re-plan on task/reminder/setting change, start, resume, time-zone change, restore. Packages to add with `flutter pub add` (read their READMEs first): `flutter_local_notifications`, `timezone`, `flutter_timezone`, `workmanager`, `permission_handler`.
3. **Android**: channels (§3.16), exact-alarm flow with inexact fallback, reboot restore, notification actions (Complete, Snooze) in a background isolate that opens the same database, completes or snoozes, advances recurrence (reuse `TaskActions`' logic without the UI parts: extract the repeat/close core into something the isolate can call), and re-plans.
4. **Windows**: app identity for toasts, buttons working, behaviour when closed to tray and when not running (test, then state it in README and the troubleshooting screen).
5. **UI**: Reminders row in the date picker and Reminder chip in the composer; default reminder for timed tasks (setting `defaultReminderOffset`); permission request on the first reminder with one sentence; "Reminders not arriving?" screen; snooze choices when a notification opens the task.
6. **Recurrence leftovers**: custom repeat editor (interval, weekdays, nth weekday, last day, end by date or count, from completion) behind "Custom…" in the repeat menus; projected occurrences (lighter, read-only rows) in Upcoming (and Calendar in M4) — `TaskRowModel.projected` exists and `TaskRow` already renders it read-only.
7. Acceptance needs a real Android device or emulator: reminder 2 minutes ahead fires with the app swiped away and after a reboot; Complete from the notification updates the task.

## After M3 (owner's requests, 2026-11-30)

- **Device calendar sync** (see DECISIONS): Android writes timed tasks to a chosen device calendar, so Google Calendar picks them up; Windows exports `.ics`. No `INTERNET` permission.
- **Windows mini window**: frameless, optionally always-on-top window with today's tasks, checkboxes and add.

## Notes that save time

- Flutter places several `WidgetSpan`s in the wrong slots inside right-to-left text. Never build a mixed icon/text line as one `Text.rich`; use a `Row` (see the metadata line in `task_row.dart`).
- Rows in `TaskListView` must keep a fixed widget shape (`_RowMotion`); wrapping or unwrapping a row conditionally rebuilds it and drops gestures in flight. A row's key is `r:<group>:<identity>`; a lingering completed copy borrows its task's identity.
- ICU select keys must not be `date`, `time` or `number` (reserved words): `recognisedHint` uses `day`, `clock`, `length`.
- Editing a file with a shell script makes the tooling echo the whole file back; prefer the Edit tool, especially for the ARB files. Python heredocs lose backslashes on this machine (`\n` in a Dart string becomes a real newline).
- Widget tests use a real in-memory SQLite database: use `pumpApp` and `settle(tester)` from `test/support/harness.dart`, and `tester.runAsync` for direct repository calls. A swipe in a test needs `tester.timedDrag`, not `tester.drag`.
- `settle` advances the fake clock enough for a completed row to stop lingering (600 ms). To look at a row while it lingers, pump briefly instead (see `briefly` in `test/features/today/today_screen_test.dart`).
- Pump after `enterText` before tapping a button whose enabled state depends on the text.
- A hardware Enter in the quick-add field arrives as a typed line break in tests: see `pressEnter` in `test/features/quick_add/quick_add_widget_test.dart`.
- Modifying a provider from `didUpdateWidget` throws; defer it to a post-frame callback (as `DayArc` does for `onCelebrated`).
- `flutter test` occasionally dies at load with a Dart VM crash dump (`===== CRASH =====`) after test processes were killed; running it again works.
- Drift transactions nest; `TaskRepository.transaction` wraps multi-step writes so watchers see one update.

## What M0 and M1 delivered

- M0: scaffold for Android and Windows, tokens and both themes, three languages with `Fmt` and the calendar systems, adaptive shell (bottom bar, rail, sidebar), Settings (General, Appearance), About, launcher icons and Android splash.
- M1: Drift database with the whole schema of §8; repositories behind interfaces; lists, folders, sections, tags; task rows with the tile checkbox; detail as sheet, slide-over or third pane; nested subtasks; priorities; complete with the 600 ms linger and undo (snackbar and Ctrl+Z); drag reordering with nesting and across sections; multi-select with a bulk bar; swipe actions; smart lists (Tomorrow, Next 7 days, All, Completed, Won't do, Trash); the seeder (`tool/seed_main.dart`).
- Still placeholders: Calendar, Matrix, Habits, Focus, Statistics, Countdowns.

## Machine notes

- Flutter 3.47.3, Dart 3.13.3, Windows 11. Android SDK licences are accepted.
- The project is on `F:` and the pub cache on `C:`. Kotlin incremental compilation fails across drives, so `android/gradle.properties` sets `kotlin.incremental=false`.
- `build_runner` no longer accepts `--delete-conflicting-outputs`; plain `dart run build_runner build` is enough. `build.yaml` limits Drift to `lib/core/database/`.
- A first Windows build takes about six minutes (native assets for SQLite and the window library); later builds take about four.
- In shell heredocs on this machine, backslashes are collapsed. Write helper scripts to a file instead of piping them inline.
- The app's data on Windows is in `%APPDATA%\6arshid\To Do List App for Everyday\everyday_todo.sqlite`.
- `PROMPT.md` is in `.gitignore` (the owner's choice) and is not committed.
