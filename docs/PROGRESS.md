# Progress

The specification is `PROMPT.md`. Decisions are in `docs/DECISIONS.md`. Branch: `build/v1`.

## Milestones

- [x] **M0 Foundation** — scaffold, lints, `CLAUDE.md`, fonts, tokens and both themes, three languages with the formatting service, router and adaptive shell, icons and splash, Settings (General, Appearance) and About.
- [x] **M1 Tasks** — database and repositories; Inbox, lists, folders, sections; task rows and detail; subtasks; priority; tags; complete, undo, reorder, multi-select; Trash; the seeder.
- [ ] **M2 Dates and capture** — next. Calendar systems are done (M0); still to build: the custom date picker, the natural-language parser in three languages, the full composer with chips, Today with the Day Arc, Upcoming.
- [ ] M3 Reminders and recurrence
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

## Where things stand

### M1 (done)

- Gates passed: analyze clean, 295 tests, Windows debug build, Android debug APK.
- Golden images reviewed: a list with sections, a list with nested subtasks, the Lists hub, task detail (sheet and pane), Inbox, empty Trash.
- What works: add (inline row on desktop, floating button and composer on touch), rename and notes saving as you type, complete with the tile animation and the 600 ms linger, undo by snackbar and Ctrl+Z, drag reordering with nesting and across sections, indent and outdent, four priority levels, tags, move between lists, pin, won't do, note items, multi-select with a bulk bar, swipe actions, Trash with restore and 30-day purge, lists with colour and emoji, folders, sections, sort and group, smart lists (Tomorrow, Next 7 days, All, Completed, Won't do, Trash), tag pages.
- Still plain in M1 and replaced in M2: the composer takes a title only (no recognition, no chips), and dates are set from the quick schedule menu (Today, Tomorrow, This weekend, Next week, No date).
- Today, Upcoming, Calendar, Matrix, Habits, Focus, Statistics and Countdowns are still placeholder screens.

### Notes for M2

- `scheduleWithPicker` in `schedule_menu.dart` is the hook the date picker registers to add "Pick a date" to the schedule menu.
- `QuickAdd.draftFor` builds the draft from the add context; the parser result should be merged there.
- `groupByDay` and `TaskViewBuilder` (in `task_view.dart`) already produce the groups Today and Upcoming need; `GroupKind.timed` / `allDay` and `TimePlacement.leading` are reserved for Today.
- `SmartList.today` exists as a query in `SmartListScreen` but the Today destination has its own screen to build.

## Machine notes

- Flutter 3.47.3, Dart 3.13.3, Windows 11. Android SDK licences are accepted.
- The project is on `F:` and the pub cache on `C:`. Kotlin incremental compilation fails across drives, so `android/gradle.properties` sets `kotlin.incremental=false`.
- `build_runner` no longer accepts `--delete-conflicting-outputs`; plain `dart run build_runner build` is enough. `build.yaml` limits Drift to `lib/core/database/`.
- A first Windows build takes about six minutes (native assets for SQLite and the window library); later builds are fast.
- In shell heredocs on this machine, backslashes are collapsed. Write helper scripts to a file instead of piping them inline.
- `flutter test` occasionally dies at load with a Dart VM crash dump (`===== CRASH =====`) after test processes were killed; running it again works.
- Widget tests talk to a real in-memory SQLite database, so they use `settle(tester)` from `test/support/harness.dart` (real waits plus frame pumps) instead of a bare `pumpAndSettle`.
