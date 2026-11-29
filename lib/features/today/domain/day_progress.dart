import '../../../core/time/day.dart';
import '../../tasks/domain/task.dart';

/// How far through today's plan the user is: the tasks planned for today
/// that are done, out of all planned for today. Overdue tasks are not
/// today's until they are moved to today; dropped tasks and note items do
/// not count.
class DayProgress {
  const DayProgress(this.done, this.total);

  static const empty = DayProgress(0, 0);

  final int done;
  final int total;

  int get left => total - done;

  bool get isEmpty => total == 0;

  /// Every task planned for today is done.
  bool get isComplete => total > 0 && done >= total;

  double get fraction => total == 0 ? 0 : (done / total).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is DayProgress && other.done == done && other.total == total;

  @override
  int get hashCode => Object.hash(done, total);

  @override
  String toString() => 'DayProgress($done/$total)';
}

DayProgress dayProgressOf(Iterable<Task> tasks, Day today) {
  var done = 0;
  var total = 0;
  for (final task in tasks) {
    if (task.isNote || task.isDeleted || task.dueDate != today) continue;
    if (task.status == TaskStatus.wontDo) continue;
    total++;
    if (task.isDone) done++;
  }
  return DayProgress(done, total);
}
