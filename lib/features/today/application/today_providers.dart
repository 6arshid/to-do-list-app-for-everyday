import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../domain/day_progress.dart';

/// Everything Today shows, in one live query: what is left up to today and
/// what was closed today (planned for today, or closed today).
final todayQueryProvider = Provider<TaskQuery>((ref) {
  final today = ref.watch(todayProvider);
  return TaskQuery(
    dueTo: today,
    closedDueFrom: today,
    closedSince: today.atMinutes(0).toUtc(),
  );
});

final todayItemsProvider = Provider<AsyncValue<List<TaskItem>>>(
    (ref) => ref.watch(tasksProvider(ref.watch(todayQueryProvider))));

/// Today's tasks done out of planned, for the Day Arc.
final dayProgressProvider = Provider<DayProgress>((ref) {
  final items = ref.watch(todayItemsProvider).value ?? const <TaskItem>[];
  return dayProgressOf(
      [for (final item in items) item.task], ref.watch(todayProvider));
});
