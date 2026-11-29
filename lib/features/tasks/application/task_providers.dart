import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../lists/domain/list_repository.dart';
import '../../lists/domain/task_list.dart';
import '../../tags/domain/tag.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// Repositories are overridden at start-up with the database-backed
/// implementations; nothing above the data layer knows about the database.
final taskRepositoryProvider = Provider<TaskRepository>(
    (ref) => throw UnimplementedError('taskRepositoryProvider not wired'));

final listRepositoryProvider = Provider<ListRepository>(
    (ref) => throw UnimplementedError('listRepositoryProvider not wired'));

final tagRepositoryProvider = Provider<TagRepository>(
    (ref) => throw UnimplementedError('tagRepositoryProvider not wired'));

/// Generates row ids. Tests override it to get predictable ones.
final idGeneratorProvider = Provider<String Function()>(
    (ref) => throw UnimplementedError('idGeneratorProvider not wired'));

// ------------------------------------------------------------------ lists

final listsProvider = StreamProvider<List<TaskList>>(
    (ref) => ref.watch(listRepositoryProvider).watchLists());

final foldersProvider = StreamProvider<List<Folder>>(
    (ref) => ref.watch(listRepositoryProvider).watchFolders());

final sectionsProvider = StreamProvider.autoDispose
    .family<List<Section>, String>((ref, listId) =>
        ref.watch(listRepositoryProvider).watchSections(listId));

final allSectionsProvider = StreamProvider<List<Section>>(
    (ref) => ref.watch(listRepositoryProvider).watchAllSections());

final listsByIdProvider = Provider<Map<String, TaskList>>((ref) {
  final lists = ref.watch(listsProvider).value ?? const <TaskList>[];
  return {for (final list in lists) list.id: list};
});

final listProvider = Provider.autoDispose.family<TaskList?, String>(
    (ref, id) => ref.watch(listsByIdProvider)[id]);

// ------------------------------------------------------------------- tags

final tagsProvider = StreamProvider<List<Tag>>(
    (ref) => ref.watch(tagRepositoryProvider).watchTags());

final tagsByIdProvider = Provider<Map<String, Tag>>((ref) {
  final tags = ref.watch(tagsProvider).value ?? const <Tag>[];
  return {for (final tag in tags) tag.id: tag};
});

// ------------------------------------------------------------------ tasks

/// The tasks matching a query, kept live.
final tasksProvider = StreamProvider.autoDispose
    .family<List<TaskItem>, TaskQuery>(
        (ref, query) => ref.watch(taskRepositoryProvider).watch(query));

final taskProvider = StreamProvider.autoDispose.family<TaskItem?, String>(
    (ref, id) => ref.watch(taskRepositoryProvider).watchTask(id));

final remindersProvider = StreamProvider.autoDispose
    .family<List<Reminder>, String>((ref, taskId) =>
        ref.watch(taskRepositoryProvider).watchReminders(taskId));

/// Open-task counts for the navigation.
final taskCountsProvider = StreamProvider<TaskCounts>((ref) =>
    ref.watch(taskRepositoryProvider).watchCounts(ref.watch(todayProvider)));
