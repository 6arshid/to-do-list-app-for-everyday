import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/quick_add/presentation/quick_add_editor.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

final field = find.byKey(const ValueKey('quick-add-field'));

Future<List<Task>> allTasks(WidgetTester tester, TestApp app) async {
  late List<Task> tasks;
  await tester.runAsync(() async {
    tasks = [
      for (final item in await app.data.tasks.find(const TaskQuery()))
        item.task
    ];
  });
  return tasks;
}

Future<Map<String, List<String>>> tagNamesOf(
    WidgetTester tester, TestApp app, List<String> ids) async {
  late Map<String, List<String>> names;
  await tester.runAsync(() async {
    final tags = {for (final tag in await app.data.tags.getTags()) tag.id: tag};
    final byTask = await app.data.tags.tagIdsForTasks(ids);
    names = {
      for (final MapEntry(:key, :value) in byTask.entries)
        key: [for (final id in value) tags[id]!.name]
    };
  });
  return names;
}

/// Opens the composer on a phone, or focuses the add row on a desktop.
Future<void> openQuickAdd(WidgetTester tester, AppConfig config) async {
  if (config.isDesktop) {
    await tester.tap(field);
  } else {
    await tester.tap(find.byType(FloatingActionButton));
  }
  await settle(tester);
}

/// Presses Enter the way a hardware keyboard does in a multi-line field:
/// the line break arrives as typed text.
Future<void> pressEnter(WidgetTester tester) async {
  final text = tester.widget<TextField>(field).controller!.text;
  tester.testTextInput.updateEditingValue(TextEditingValue(
    text: '$text\n',
    selection: TextSelection.collapsed(offset: text.length + 1),
  ));
  await settle(tester);
}

void main() {
  group('typing a sentence saves a scheduled task', () {
    final cases = <AppLanguage, (String, String, String, int)>{
      AppLanguage.en: ('Buy milk tomorrow 5pm #home !1', 'Buy milk', '2026-11-29', 17 * 60),
      AppLanguage.fa: ('خرید نان فردا ساعت ۸ صبح', 'خرید نان', '2026-11-29', 8 * 60),
      AppLanguage.da: ('Ring til tandlægen i morgen kl. 9', 'Ring til tandlægen', '2026-11-29', 9 * 60),
    };
    for (final MapEntry(key: language, value: c) in cases.entries) {
      for (final desktop in [false, true]) {
        final config = AppConfig(
          language: language,
          size: desktop ? desktopSize : phoneSize,
          location: Routes.inbox,
        );
        testWidgets('${language.code} ${desktop ? 'desktop' : 'phone'}',
            (tester) async {
          final app = await pumpApp(tester, config);
          await openQuickAdd(tester, config);
          await tester.enterText(field, c.$1);
          await settle(tester);
          if (desktop) {
            await pressEnter(tester);
          } else {
            await tester.tap(find.byKey(const ValueKey('quick-add-send')));
            await settle(tester);
          }

          final tasks = await allTasks(tester, app);
          expect(tasks, hasLength(1));
          final task = tasks.single;
          expect(task.title, c.$2);
          expect(task.dueDate?.toIso(), c.$3);
          expect(task.dueMinutes, c.$4);
          expect(task.listId, inboxListId);
          if (language == AppLanguage.en) {
            expect(task.priority, Priority.high);
            expect((await tagNamesOf(tester, app, [task.id]))[task.id],
                ['home']);
          }
          // The field is empty and ready for the next task.
          expect(tester.widget<TextField>(field).controller!.text, isEmpty);
        });
      }
    }
  });

  testWidgets('keyboard only: Ctrl+N, a sentence, Enter', (tester) async {
    const config = AppConfig(size: desktopSize, location: Routes.today);
    final app = await pumpApp(tester, config);

    Future<void> ctrlN() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
    }

    /// Whether the focus is in an add row on the screen in view.
    bool focusedInView() {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return false;
      final editor = focused.findAncestorWidgetOfExactType<QuickAddEditor>();
      return editor != null &&
          TickerMode.getValuesNotifier(focused).value.enabled;
    }

    // Upcoming keeps Today's branch alive behind it; Ctrl+N must pick the
    // row in view.
    await tester.tap(find.text('Upcoming').first);
    await settle(tester);
    await ctrlN();
    expect(focusedInView(), isTrue);

    tester.testTextInput.enterText('Plan the trip fri 9am !2');
    await settle(tester);
    await pressEnter(tester);

    final task = (await allTasks(tester, app)).single;
    expect(task.title, 'Plan the trip');
    expect(task.dueDate, const Day(2026, 12, 4));
    expect(task.dueMinutes, 9 * 60);
    expect(task.priority, Priority.medium);
  });

  testWidgets('adding from Today plans the task for today', (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.today));
    await openQuickAdd(tester, const AppConfig());
    await tester.enterText(field, 'Water the plants');
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('quick-add-send')));
    await settle(tester);
    final task = (await allTasks(tester, app)).single;
    expect(task.dueDate, Day.fromDateTime(referenceNow));
  });

  testWidgets('tapping a highlight keeps that word in the title',
      (tester) async {
    const config = AppConfig(size: desktopSize, location: Routes.inbox);
    final app = await pumpApp(tester, config);
    await openQuickAdd(tester, config);
    await tester.enterText(field, 'Read tomorrow');
    await settle(tester);
    // The date chip mirrors the recognised word.
    expect(find.text('Tomorrow'), findsWidgets);

    // Tap in the middle of "tomorrow".
    final editable = tester.state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)));
    final RenderEditable render = editable.renderEditable;
    final caret = render.getLocalRectForCaret(const TextPosition(offset: 9));
    await tester.tapAt(render.localToGlobal(caret.center));
    await settle(tester);

    await pressEnter(tester);
    final task = (await allTasks(tester, app)).single;
    expect(task.title, 'Read tomorrow');
    expect(task.dueDate, isNull);
  });

  testWidgets('pasting several lines offers one task per line',
      (tester) async {
    final app = await pumpApp(
        tester, const AppConfig(location: Routes.inbox));
    await openQuickAdd(tester, const AppConfig());
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: 'Milk\nBread tomorrow\n\nEggs',
      selection: TextSelection.collapsed(offset: 25),
    ));
    await settle(tester);
    expect(find.text('Add 3 tasks?'), findsOneWidget);
    expect(find.text('The text you pasted has 3 lines.'), findsOneWidget);

    await tester.tap(find.text('Add 3 tasks'));
    await settle(tester);
    final tasks = await allTasks(tester, app);
    expect({for (final t in tasks) t.title}, {'Milk', 'Bread', 'Eggs'});
    expect(tasks.firstWhere((t) => t.title == 'Bread').dueDate?.toIso(),
        '2026-11-29');
  });

  testWidgets('keeping pasted lines as one task joins them', (tester) async {
    await pumpApp(tester, const AppConfig(location: Routes.inbox));
    await openQuickAdd(tester, const AppConfig());
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: 'Pack\nthe bag',
      selection: TextSelection.collapsed(offset: 12),
    ));
    await settle(tester);
    await tester.tap(find.text('Keep as one task'));
    await settle(tester);
    expect(tester.widget<TextField>(field).controller!.text, 'Pack the bag');
  });

  testWidgets('# and @ suggest tags and lists; the keyboard picks one',
      (tester) async {
    const config = AppConfig(
      size: desktopSize,
      location: Routes.inbox,
      seed: _seedTagsAndLists,
    );
    final app = await pumpApp(tester, config);
    await openQuickAdd(tester, config);
    await tester.enterText(field, 'Buy stamps #er');
    await settle(tester);
    // Inside the editor: the sidebar lists the same tag.
    final inEditor = find.byType(QuickAddEditor);
    expect(find.descendant(of: inEditor, matching: find.text('errand')),
        findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(tester.widget<TextField>(field).controller!.text,
        'Buy stamps #errand ');

    await tester.enterText(field, 'Buy stamps #errand @Wo');
    await settle(tester);
    final suggestion =
        find.descendant(of: inEditor, matching: find.text('Work trips'));
    expect(suggestion, findsOneWidget);
    await tester.tap(suggestion);
    await settle(tester);
    expect(tester.widget<TextField>(field).controller!.text,
        'Buy stamps #errand @Work trips ');

    await pressEnter(tester);
    final task = (await allTasks(tester, app)).single;
    expect(task.title, 'Buy stamps');
    late List<TaskList> lists;
    await tester.runAsync(() async => lists = await app.data.lists.getLists());
    expect(lists.firstWhere((l) => l.id == task.listId).name, 'Work trips');
    expect((await tagNamesOf(tester, app, [task.id]))[task.id], ['errand']);
  });

  testWidgets('a chip picked by hand wins over the typed word',
      (tester) async {
    const config = AppConfig(size: desktopSize, location: Routes.inbox);
    final app = await pumpApp(tester, config);
    await openQuickAdd(tester, config);
    await tester.enterText(field, 'Report !3');
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('quick-add-priority')));
    await settle(tester);
    await tester.tap(find.text('High').last);
    await settle(tester);
    await tester.tap(field);
    await pressEnter(tester);
    final task = (await allTasks(tester, app)).single;
    expect(task.priority, Priority.high);
    // The cancelled "!3" stays in the title as typed.
    expect(task.title, 'Report !3');
  });
}

Future<void> _seedTagsAndLists(TestData data) async {
  await data.tags.findOrCreate('errand');
  await data.tags.findOrCreate('home');
  await data.lists.createList(name: 'Work trips', color: 'lapis');
}
