import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

final today = Day.fromDateTime(referenceNow);

Future<void> _seed(TestData data) async {
  await data.tasks.create(TaskDraft(
      title: 'Stand-up', listId: inboxListId, dueDate: today, dueMinutes: 540));
  await data.tasks.create(TaskDraft(
      title: 'Report', listId: inboxListId, dueDate: today.addDays(1)));
  await data.tasks.create(TaskDraft(
      title: 'Call mom', listId: inboxListId, dueDate: today.addDays(2)));
}

Future<Task> titled(WidgetTester tester, TestApp app, String title) async {
  late Task task;
  await tester.runAsync(() async {
    final items = await app.data.tasks.find(const TaskQuery());
    task = items.firstWhere((item) => item.task.title == title).task;
  });
  return task;
}

void main() {
  testWidgets('an agenda by day; empty days invite adding', (tester) async {
    await pumpApp(
        tester, const AppConfig(location: Routes.upcoming, seed: _seed));
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    // Tuesday 1 December has nothing: a thin row with an add button.
    expect(find.text('Tue 1 Dec'), findsOneWidget);
    expect(find.text('Nothing planned'), findsWidgets);
    expect(find.byTooltip('Add to this day'), findsWidgets);
  });

  testWidgets('dragging a task onto another day reschedules it',
      (tester) async {
    final app = await pumpApp(
        tester,
        const AppConfig(
            size: desktopSize, location: Routes.upcoming, seed: _seed));
    // From tomorrow's row to just under Monday's header.
    final from = tester.getCenter(find.text('Report'));
    final to = tester.getBottomLeft(find.text('Monday')) + const Offset(0, 6);
    final gesture =
        await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, Offset(from.dx, to.dy), i / 10)!);
      await tester.pump(const Duration(milliseconds: 30));
    }
    await gesture.up();
    await settle(tester);

    expect((await titled(tester, app, 'Report')).dueDate, today.addDays(2));
  });

  testWidgets('tapping a day in the strip brings it to the top',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
        tester, const AppConfig(location: Routes.upcoming, seed: _seed));
    await tester.tap(find.byTooltip('Next week'));
    await settle(tester);
    // The strip now shows Monday 30 November to Sunday 6 December.
    await tester.tap(find.bySemanticsLabel('Sunday 6 December'));
    await settle(tester);
    final header = find.text('Sun 6 Dec');
    expect(header, findsOneWidget);
    expect(tester.getTopLeft(header).dy, lessThan(260));
    // The way back to today appears in the title row.
    expect(find.byTooltip('Go to today'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('adding to an empty day plans the task for it', (tester) async {
    final app = await pumpApp(
        tester,
        const AppConfig(
            size: desktopSize, location: Routes.upcoming, seed: _seed));
    // The first empty day is Tuesday 1 December.
    await tester.tap(find.byTooltip('Add to this day').first);
    await settle(tester);
    final field = find.byKey(const ValueKey('quick-add-field'));
    await tester.enterText(field.last, 'Dentist');
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    // Escape closed the dialog without adding; open it again and add.
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(find.byTooltip('Add to this day').first);
    await settle(tester);
    await tester.enterText(field.last, 'Dentist');
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('quick-add-send')));
    await settle(tester);
    expect((await titled(tester, app, 'Dentist')).dueDate, today.addDays(3));
  });
}
