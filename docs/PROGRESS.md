# Progress

The specification is `PROMPT.md`. Decisions are in `docs/DECISIONS.md`. Branch: `build/v1`.

## Milestones

- [x] **M0 Foundation** — scaffold, lints, `CLAUDE.md`, fonts, tokens and both themes, three languages with the formatting service, router and adaptive shell, icons and splash, Settings (General, Appearance) and About.
- [ ] **M1 Tasks** — in progress (see "Where things stand").
- [ ] M2 Dates and capture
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

### M0 (done)

- Gates passed: analyze clean, 101 tests, Windows debug build, Android debug APK, Windows binary launches with the right title.
- Golden images reviewed for Settings and About (three languages, Day and Night, phone and desktop).
- Today, Upcoming, Lists, Habits, Focus, Calendar, Matrix, Statistics and Countdowns are placeholder screens that carry the real titles and navigation.
- Settings live in memory until M1 wires the database.

### M1 (in progress)

Written, not yet wired into `main`:

- Domain: `Task`, `TaskPatch`, `TaskDraft`, reminders, lists/folders/sections, tags, `TaskQuery`, sort and group (`task_view.dart`), fractional positions, search normalisation.
- Database: full Drift schema for every table in §8 (`lib/core/database/`), schema version 1.
- Repositories: tasks, lists, tags, settings (Drift implementations in each feature's `data/`).
- Application: providers, `TaskActions` (every change undoable), undo stack, UI state (selection, lingering completion, open task).

Next in M1: strings for the task screens, tile checkbox and task row, list screen with sections, task detail (sheet and pane), Lists hub and sidebar lists, Trash, multi-select bar, seeder, tests and goldens.

## Machine notes

- Flutter 3.47.3, Dart 3.13.3, Windows 11. Android SDK licences are accepted.
- The project is on `F:` and the pub cache on `C:`. Kotlin incremental compilation fails across drives, so `android/gradle.properties` sets `kotlin.incremental=false`.
- `build_runner` no longer accepts `--delete-conflicting-outputs`; plain `dart run build_runner build` is enough. `build.yaml` limits Drift to `lib/core/database/`.
- A first Windows build takes about six minutes (native assets for SQLite and the window library); later builds are fast.
- In shell heredocs on this machine, backslashes are collapsed. Write helper scripts to a file instead of piping them inline.
