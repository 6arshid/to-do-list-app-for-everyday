import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/design/widgets/tile_checkbox.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:everyday_todo/features/tasks/presentation/task_detail.dart';
import 'package:everyday_todo/features/tasks/presentation/task_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

Future<void> seedThree(TestData data) async {
  for (final title in ['Alpha', 'Beta', 'Gamma']) {
    await data.tasks.create(TaskDraft(title: title, listId: inboxListId));
  }
}

Future<Task> taskTitled(WidgetTester tester, TestApp app, String title) async {
  late Task task;
  await tester.runAsync(() async {
    final all = await app.data.tasks
        .find(const TaskQuery(includeArchivedLists: true));
    task = all.firstWhere((item) => item.task.title == title).task;
  });
  return task;
}

Finder rowOf(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TaskRow));

void main() {
  testWidgets('the Inbox lists its tasks and invites when empty',
      (tester) async {
    await pumpApp(tester, const AppConfig(location: Routes.inbox));
    expect(
        find.text('Your inbox is empty. Write down whatever is on your mind.'),
        findsOneWidget);
  });

  testWidgets('completing a task strikes it, then moves it to Completed',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    expect(find.byType(TaskRow), findsNWidgets(3));

    await tester.tap(find.descendant(
        of: rowOf('Beta'), matching: find.byType(TileCheckbox)));
    await settle(tester);

    expect((await taskTitled(tester, app, 'Beta')).isDone, isTrue);
    expect(find.text('Task completed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    // After the pause the row has left for the collapsed Completed group.
    await tester.pump(LingeringTasks.delay);
    await settle(tester);
    expect(find.text('Completed'), findsOneWidget);
    expect(rowOf('Beta'), findsNothing);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect((await taskTitled(tester, app, 'Beta')).isOpen, isTrue);
    expect(rowOf('Beta'), findsOneWidget);
  });

  testWidgets('tapping a row opens the detail sheet on a phone',
      (tester) async {
    await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    await tester.tap(find.text('Alpha'));
    await settle(tester);
    expect(find.byType(TaskDetail), findsOneWidget);
    expect(find.text('Subtasks'), findsOneWidget);
  });

  testWidgets('on a wide window the detail is the third pane',
      (tester) async {
    final app = await pumpApp(
        tester,
        const AppConfig(
            size: desktopSize, location: Routes.inbox, seed: seedThree));
    await tester.tap(find.text('Alpha'));
    await settle(tester);
    expect(find.byType(TaskDetail), findsOneWidget);
    // The list stays visible beside it.
    expect(rowOf('Gamma'), findsOneWidget);

    // Edits save as you type: there is no Save button.
    final title = find.descendant(
        of: find.byType(TaskDetail), matching: find.byType(TextField));
    await tester.enterText(title.first, 'Alpha renamed');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect((await taskTitled(tester, app, 'Alpha renamed')).title,
        'Alpha renamed');
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('the desktop add row creates tasks and keeps the field ready',
      (tester) async {
    final app = await pumpApp(tester,
        const AppConfig(size: desktopSize, location: Routes.inbox));
    final field = find.widgetWithText(TextField, 'Add a task');
    await tester.enterText(field, 'First');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await tester.enterText(field, 'Second');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(rowOf('First'), findsOneWidget);
    expect(rowOf('Second'), findsOneWidget);
    expect((await taskTitled(tester, app, 'Second')).listId, inboxListId);
  });

  testWidgets('the floating button opens the composer on a phone',
      (tester) async {
    await pumpApp(tester, const AppConfig(location: Routes.inbox));
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'From the composer');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    // The composer stays open, empty, for the next task.
    expect(find.byType(TextField), findsWidgets);
    await tester.pageBack();
    await settle(tester);
    expect(rowOf('From the composer'), findsOneWidget);
  });

  testWidgets('long press selects on touch; the bar edits in bulk',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    await tester.longPress(find.text('Alpha'));
    await settle(tester);
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Gamma'));
    await settle(tester);
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await settle(tester);
    expect(rowOf('Alpha'), findsNothing);
    expect(rowOf('Gamma'), findsNothing);
    expect(rowOf('Beta'), findsOneWidget);
    expect((await taskTitled(tester, app, 'Beta')).isDeleted, isFalse);
    expect(app.container.read(selectionProvider), isEmpty);
  });

  testWidgets('Ctrl-click and Shift-click select on desktop', (tester) async {
    final app = await pumpApp(
        tester,
        const AppConfig(
            size: desktopSize, location: Routes.inbox, seed: seedThree));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text('Alpha'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(app.container.read(selectionProvider), hasLength(1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('Gamma'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);
    expect(app.container.read(selectionProvider), hasLength(3));
    expect(find.text('3 selected'), findsOneWidget);
  });

  testWidgets('deleted tasks show in Trash and can be restored',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    final alpha = await taskTitled(tester, app, 'Alpha');
    await tester.runAsync(() => app.data.tasks.update(
        alpha.id, TaskPatch(deletedAt: Opt(app.data.clock.nowUtc()))));
    app.container
        .read(routerProvider)
        .go(Routes.smart(SmartList.trash.name));
    await settle(tester);
    expect(rowOf('Alpha'), findsOneWidget);
    expect(find.text('Deleted tasks stay here for 30 days.'), findsOneWidget);

    // A deleted task is read-only: tapping it offers restore or delete.
    await tester.tap(find.text('Alpha'));
    await settle(tester);
    await tester.tap(find.text('Restore'));
    await settle(tester);
    expect((await taskTitled(tester, app, 'Alpha')).isDeleted, isFalse);
  });

  for (final language in AppLanguage.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
          'task screens do not overflow in ${language.code} at ${scale}x',
          (tester) async {
        final app = await pumpApp(
            tester,
            AppConfig(
                language: language,
                textScale: scale,
                demo: true,
                location: Routes.lists));
        expect(tester.takeException(), isNull, reason: 'lists hub');
        late List<TaskList> lists;
        await tester.runAsync(
            () async => lists = await app.data.lists.getLists());
        for (final list in lists) {
          app.container.read(routerProvider).go(Routes.list(list.id));
          await settle(tester, rounds: 2);
          expect(tester.takeException(), isNull, reason: list.name);
        }
      });
    }
  }

  // A swipe as a finger makes it: several moves with frames in between.
  Future<void> swipe(WidgetTester tester, String title, double dx) async {
    await tester.timedDrag(
        find.text(title), Offset(dx, 0), const Duration(milliseconds: 300));
    await settle(tester);
  }

  testWidgets('swiping start-to-end completes, in both text directions',
      (tester) async {
    // In Persian, start-to-end is right-to-left.
    final app = await pumpApp(
        tester,
        const AppConfig(
            language: AppLanguage.fa,
            location: Routes.inbox,
            seed: seedThree));
    await swipe(tester, 'Alpha', -260);
    expect((await taskTitled(tester, app, 'Alpha')).isDone, isTrue);
    // The opposite way only reveals actions; nothing is completed.
    await swipe(tester, 'Beta', 200);
    expect((await taskTitled(tester, app, 'Beta')).isOpen, isTrue);
    expect(find.bySemanticsLabel('حذف'), findsOneWidget);

    // And in English it is left-to-right.
    final english = await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    await swipe(tester, 'Beta', 260);
    expect((await taskTitled(tester, english, 'Beta')).isDone, isTrue);
    await swipe(tester, 'Gamma', -200);
    expect((await taskTitled(tester, english, 'Gamma')).isOpen, isTrue);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
  });

  testWidgets('the first touch on a row is never lost', (tester) async {
    // A row that has just appeared must take a swipe straight away: its
    // enter animation may not rebuild it under the finger.
    final app = await pumpApp(tester, const AppConfig(location: Routes.inbox));
    await tester.runAsync(() => app.data.tasks
        .create(const TaskDraft(title: 'Fresh', listId: inboxListId)));
    await settle(tester);
    await swipe(tester, 'Fresh', 260);
    expect((await taskTitled(tester, app, 'Fresh')).isDone, isTrue);
  });

  testWidgets('a long press that moves reorders instead of selecting',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.inbox, seed: seedThree));
    final from = tester.getCenter(find.text('Alpha'));
    final to = tester.getCenter(find.text('Gamma'));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 700));
    for (var i = 1; i <= 6; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 6)! + const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await gesture.up();
    await settle(tester);

    expect(app.container.read(selectionProvider), isEmpty);
    late List<String> order;
    await tester.runAsync(() async {
      final items =
          await app.data.tasks.find(const TaskQuery(listId: inboxListId));
      order = [for (final item in items) item.task.title];
    });
    expect(order, ['Beta', 'Gamma', 'Alpha']);
  });
}
