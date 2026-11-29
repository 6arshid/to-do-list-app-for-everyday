import 'package:drift/drift.dart';

import '../../features/lists/domain/task_list.dart';
import '../../features/tags/domain/tag.dart';
import '../../features/tasks/domain/task.dart';
import '../l10n/calendar/calendar_system.dart';
import '../time/day.dart';
import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The single SQLite database. Only the data layer touches it; everything
/// else goes through repository interfaces.
@DriftDatabase(tables: [
  Folders,
  TaskLists,
  Sections,
  Tasks,
  Tags,
  TaskTags,
  Reminders,
  Attachments,
  Filters,
  Habits,
  HabitLogs,
  FocusSessions,
  Countdowns,
  Templates,
  SettingsEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump this with every schema change, add a step to [migration], and
  /// export the new schema with `dart run drift_dev schema dump`.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // No released schema precedes version 1.
        },
      );

  /// Every table in a stable order, for backup, restore and "delete all".
  List<TableInfo<Table, Object?>> get orderedTables => [
        folders,
        taskLists,
        sections,
        tasks,
        tags,
        taskTags,
        reminders,
        attachments,
        filters,
        habits,
        habitLogs,
        focusSessions,
        countdowns,
        templates,
        settingsEntries,
      ];
}
