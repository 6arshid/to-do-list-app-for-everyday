import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/today/domain/day_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = Day(2026, 11, 28);
  final created = DateTime.utc(2026, 11, 1);
  var counter = 0;

  Task task({
    Day? due = today,
    TaskStatus status = TaskStatus.open,
    TaskKind kind = TaskKind.task,
    bool deleted = false,
  }) =>
      Task(
        id: 't${counter++}',
        listId: 'inbox',
        title: 'Task',
        dueDate: due,
        status: status,
        kind: kind,
        position: 1,
        createdAt: created,
        updatedAt: created,
        deletedAt: deleted ? created : null,
      );

  test('counts only what is planned for today', () {
    final progress = dayProgressOf([
      task(),
      task(status: TaskStatus.done),
      task(status: TaskStatus.done),
      task(due: today.addDays(-1)), // overdue: not today's yet
      task(due: today.addDays(1)),
      task(due: null),
      task(status: TaskStatus.wontDo), // dropped
      task(kind: TaskKind.note),
      task(deleted: true),
    ], today);
    expect(progress, const DayProgress(2, 3));
    expect(progress.left, 1);
    expect(progress.fraction, closeTo(2 / 3, 1e-9));
    expect(progress.isComplete, isFalse);
  });

  test('a day with nothing planned is empty, never complete', () {
    final progress = dayProgressOf(const [], today);
    expect(progress.isEmpty, isTrue);
    expect(progress.isComplete, isFalse);
    expect(progress.fraction, 0);
  });

  test('the day is done when every planned task is', () {
    final progress = dayProgressOf([
      task(status: TaskStatus.done),
      task(status: TaskStatus.done),
    ], today);
    expect(progress.isComplete, isTrue);
    expect(progress.fraction, 1);
  });
}
