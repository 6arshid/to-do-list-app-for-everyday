# To Do List App for Everyday

Flutter app for Android and Windows in English, Persian (RTL, Jalali) and Danish. Offline-first, no account.

- The full specification is `PROMPT.md`. Read it before changing behaviour.
- Current state, what is next and how to resume: `docs/PROGRESS.md`. One-line decisions: `docs/DECISIONS.md`.
- Work on branch `build/v1`. Commit per milestone as `M<n>: <summary>`. Do not push. Never commit keystores or `key.properties`.

## Conventions

- Feature-first: `lib/features/<feature>/{domain,data,application,presentation}`. Shared code in `lib/core/`, app wiring in `lib/app/`.
- Dependency direction: `presentation` → `application` → `domain`. `data` implements `domain` interfaces. `domain` is plain Dart: no Flutter, Drift or plugin imports.
- Only `lib/core/database/` and `lib/features/*/data/` import Drift.
- Platform features live behind interfaces in `lib/core/platform/` with a no-op implementation for the platform that lacks them. Screens only branch on layout width, never on `Platform.isX`.
- Time comes from `Clock` (`lib/core/time/clock.dart`). Never call `DateTime.now()` elsewhere.
- Dates are wall-clock values: `Day` (Gregorian `YYYY-MM-DD`) plus minutes after midnight. Never convert them to UTC. Only true instants (`createdAt`, `completedAt`) are UTC.
- No user-visible string in Dart code. Add it to all three ARB files in `lib/core/l10n/arb/` (English is the template and needs a `description`), then run `flutter gen-l10n`.
- Every number, date and time shown goes through `Fmt` (`lib/core/l10n/fmt.dart`). No widget formats a date on its own.
- Layout uses directional APIs only (`EdgeInsetsDirectional`, `AlignmentDirectional`, start/end). Use `AppIcon` for icons: Phosphor mirrors every glyph in RTL unless told otherwise.
- Colours come from tokens (`context.colors`), text styles from `context.type`. No ad-hoc hex values or font sizes in screens.
- No network calls, analytics, ads or crash reporting. The Android release manifest must not contain `INTERNET`.
- Every change to tasks goes through `TaskActions` (`lib/features/tasks/application/task_actions.dart`), which records an undo entry. Screens never call repositories to write.
- Rows in a list keep a fixed widget shape (`_RowMotion` in `task_list_view.dart`). Do not wrap or unwrap a row conditionally: it rebuilds the row and drops gestures in flight.
- Add strings by editing the three ARB files (or `python tool/l10n_merge.py batch.json`), then `flutter gen-l10n`.
- Demo data: `flutter run -d windows -t tool/seed_main.dart --dart-define=SEED=demo` (or `SEED=bulk` for 5,000 tasks).

## Commands

```
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test
flutter test --update-goldens test/golden      # images land in test/goldens/; open them and look
flutter build windows
flutter build apk --debug
```

The repository path contains spaces. Quote every path.
