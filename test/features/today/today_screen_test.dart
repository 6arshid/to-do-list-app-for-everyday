import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/design/widgets/tile_checkbox.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:everyday_todo/features/tasks/presentation/task_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

final today = Day.fromDateTime(referenceNow);

Finder rowOf(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TaskRow));

Future<void> tapTile(WidgetTester tester, String title) async {
  await tester.tap(find.descendant(
      of: rowOf(title), matching: find.byType(TileCheckbox)));
  await settle(tester);
}

/// Lets the database answer and draws a frame, without moving the clock
/// far enough for a completed row to stop lingering.
Future<void> briefly(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _seedTwoForToday(TestData data) async {
  for (final title in ['Write', 'Read']) {
    await data.tasks.create(
        TaskDraft(title: title, listId: inboxListId, dueDate: today));
  }
}

Future<void> _seedRepeating(TestData data) => data.tasks.create(TaskDraft(
      title: 'Gym',
      listId: inboxListId,
      dueDate: today,
      dueMinutes: 18 * 60,
      rrule: 'FREQ=DAILY',
    ));

void main() {
  testWidgets('Reschedule all moves the overdue tasks to today',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.today, demo: true));
    expect(find.text('Overdue'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reschedule-all')));
    await settle(tester);

    expect(find.text('Overdue'), findsNothing);
    expect(find.text('2 tasks moved to today'), findsOneWidget);
    late List<TaskItem> overdue;
    await tester.runAsync(() async {
      overdue = await app.data.tasks.find(TaskQuery(
          dueTo: today.addDays(-1), statuses: const {TaskStatus.open}));
    });
    expect(overdue, isEmpty);
  });

  testWidgets('the Day Arc counts today and says when the day is done',
      (tester) async {
    final app = await pumpApp(tester,
        const AppConfig(location: Routes.today, seed: _seedTwoForToday));
    expect(find.text('0 of 2'), findsOneWidget);

    await tapTile(tester, 'Write');
    expect(find.text('1 of 2'), findsOneWidget);

    await tapTile(tester, 'Read');
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.text('Day done.'), findsOneWidget);
    expect(app.container.read(settingsProvider).dayDoneCelebrated,
        today.toIso());

    // Reopening one brings the counter back.
    await tester.pump(LingeringTasks.delay);
    await settle(tester);
    await tester.tap(find.text('Completed'));
    await settle(tester);
    await tapTile(tester, 'Read');
    expect(find.text('1 of 2'), findsOneWidget);
  });

  testWidgets('a repeating task completes in place, then moves on',
      (tester) async {
    final app = await pumpApp(tester,
        const AppConfig(location: Routes.today, seed: _seedRepeating));
    final before = tester.element(rowOf('Gym'));

    await tester.tap(find.descendant(
        of: rowOf('Gym'), matching: find.byType(TileCheckbox)));
    await briefly(tester);
    // The completed copy has taken over the same row, checked.
    expect(rowOf('Gym'), findsOneWidget);
    expect(tester.element(rowOf('Gym')), same(before));
    expect(
        tester
            .widget<TileCheckbox>(find.descendant(
                of: rowOf('Gym'), matching: find.byType(TileCheckbox)))
            .state,
        TileState.done);

    await tester.pump(LingeringTasks.delay);
    await settle(tester);
    // Gone to the collapsed Completed group; the series is due tomorrow.
    expect(find.text('Gym'), findsNothing);
    expect(find.text('Completed'), findsOneWidget);
    late List<TaskItem> all;
    await tester.runAsync(
        () async => all = await app.data.tasks.find(const TaskQuery()));
    final series = all.firstWhere((item) => item.task.isRecurring).task;
    expect(series.dueDate, today.addDays(1));
    expect(series.isOpen, isTrue);
    expect(all.where((item) => item.task.seriesId == series.id), hasLength(1));
  });
}
