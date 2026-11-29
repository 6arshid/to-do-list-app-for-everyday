import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/database/app_database.dart';
import '../core/providers.dart';
import '../core/time/clock.dart';
import '../features/lists/data/drift_list_repository.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/tags/data/drift_tag_repository.dart';
import '../features/tasks/application/task_providers.dart';
import '../features/tasks/data/drift_task_repository.dart';

/// The open database, for the data layer only (backup, maintenance).
final appDatabaseProvider = Provider<AppDatabase>(
    (ref) => throw UnimplementedError('appDatabaseProvider not wired'));

/// Binds every repository interface to its database implementation. Used by
/// start-up and by tests, which pass an in-memory database.
List<Override> repositoryOverrides({
  required AppDatabase database,
  required Clock clock,
  required String Function() newId,
}) =>
    [
      appDatabaseProvider.overrideWithValue(database),
      clockProvider.overrideWithValue(clock),
      idGeneratorProvider.overrideWithValue(newId),
      settingsRepositoryProvider
          .overrideWithValue(DriftSettingsRepository(database, clock)),
      listRepositoryProvider
          .overrideWithValue(DriftListRepository(database, clock, newId)),
      taskRepositoryProvider
          .overrideWithValue(DriftTaskRepository(database, clock, newId)),
      tagRepositoryProvider
          .overrideWithValue(DriftTagRepository(database, clock, newId)),
    ];
