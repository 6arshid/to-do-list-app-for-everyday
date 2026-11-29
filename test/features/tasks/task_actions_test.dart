import 'package:everyday_todo/app/wiring.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/core/undo/undo_stack.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/application/task_actions.dart';
import 'package:everyday_todo/features/tasks/application/task_providers.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

void main() {
  late TestData data;
  late ProviderContainer container;
  late TaskActions actions;

  final today = Day.fromDateTime(referenceNow);

  setUp(() async {
    data = TestData();
    await data.init();
    container = ProviderContainer(
      overrides: repositoryOverrides(
          database: data.database, clock: data.clock, newId: data.newId),
    );
    // Keep the list providers alive so actions can read them.
    container.listen(listsProvider, (_, _) {});
    await container.read(listsProvider.future);
    actions = container.read(taskActionsProvider);
  });

  tearDown(() async {
    container.dispose();
    await data.close();
  });

  Future<Task> add(String title, {String? list, String? parent}) =>
      actions.add(TaskDraft(
          title: title, listId: list ?? inboxListId, parentId: parent));

  Future<Task> get(String id) async => (await data.tasks.get(id))!;

  Future<bool> undo() => container.read(undoStackProvider.notifier).undo();

  test('complete, then undo', () async {
    final task = await add('Water the plants');
    await actions.complete([task.id]);
    var stored = await get(task.id);
    expect(stored.status, TaskStatus.done);
    expect(stored.completedAt, isNotNull);
    expect(container.read(lingeringProvider), contains(task.id));
    expect(container.read(undoStackProvider)!.message, 'Task completed');

    expect(await undo(), isTrue);
    stored = await get(task.id);
    expect(stored.status, TaskStatus.open);
    expect(stored.completedAt, isNull);
    expect(container.read(lingeringProvider), isEmpty);
  });

  test('completing a parent can take its open subtasks along', () async {
    final parent = await add('Parent');
    final a = await add('a', parent: parent.id);
    final b = await add('b', parent: a.id);
    expect(await actions.openSubtaskCount(parent.id), 2);

    await actions.complete([parent.id]);
    expect((await get(a.id)).isOpen, isTrue);
    await undo();

    await actions.complete([parent.id], withSubtasks: true);
    expect((await get(parent.id)).isDone, isTrue);
    expect((await get(a.id)).isDone, isTrue);
    expect((await get(b.id)).isDone, isTrue);

    await undo();
    expect((await get(b.id)).isOpen, isTrue);
  });

  test("won't do and reopen", () async {
    final task = await add('Maybe');
    await actions.markWontDo([task.id]);
    expect((await get(task.id)).status, TaskStatus.wontDo);
    await actions.reopen([task.id]);
    final stored = await get(task.id);
    expect(stored.status, TaskStatus.open);
    expect(stored.completedAt, isNull);
  });

  test('bulk edit five tasks: priority, date, tag, move, then undo each',
      () async {
    final work = await data.lists.createList(name: 'Work');
    final tag = await data.tags.findOrCreate('urgent');
    final ids = [
      for (var i = 0; i < 5; i++) (await add('Task $i')).id,
    ];

    await actions.setPriority(ids, Priority.high);
    await actions.setDue(ids, today.addDays(1));
    await actions.addTag(ids, tag.id);
    await actions.moveToList(ids, work);

    for (final id in ids) {
      final task = await get(id);
      expect(task.priority, Priority.high);
      expect(task.dueDate, today.addDays(1));
      expect(task.listId, work.id);
    }
    expect((await data.tags.tagIdsForTasks(ids)).values,
        everyElement([tag.id]));

    await undo(); // move
    expect((await get(ids.first)).listId, inboxListId);
    await undo(); // tag
    expect(await data.tags.tagIdsForTasks(ids), isEmpty);
    await undo(); // date
    expect((await get(ids.first)).dueDate, isNull);
    await undo(); // priority
    expect((await get(ids.first)).priority, Priority.none);
  });

  test('delete goes to Trash with subtasks, restore brings them back',
      () async {
    final parent = await add('Parent');
    final child = await add('Child', parent: parent.id);

    await actions.delete([parent.id]);
    expect(await data.tasks.find(const TaskQuery()), isEmpty);
    expect((await data.tasks.find(const TaskQuery(trashed: true))).single.id,
        parent.id);
    expect(container.read(undoStackProvider)!.message,
        contains('restore it from Trash'));

    await actions.restore([parent.id]);
    final restored = await get(child.id);
    expect(restored.deletedAt, isNull);
    expect(restored.parentId, parent.id);
    expect(await data.tasks.find(const TaskQuery()), hasLength(2));
  });

  test('undo of a delete restores the rows exactly', () async {
    final task = await add('Keep me');
    final before = await get(task.id);
    await actions.delete([task.id]);
    await undo();
    expect(await get(task.id), before);
  });

  test('a restored subtask whose parent is still deleted becomes top-level',
      () async {
    final parent = await add('Parent');
    final child = await add('Child', parent: parent.id);
    await actions.delete([child.id]);
    data.clock.advance(const Duration(minutes: 1));
    await actions.delete([parent.id]);

    await actions.restore([child.id]);
    final restored = await get(child.id);
    expect(restored.deletedAt, isNull);
    expect(restored.parentId, isNull);
  });

  test('a task restored after its list was deleted returns to the Inbox',
      () async {
    final list = await data.lists.createList(name: 'Gone');
    final task = await add('Orphan', list: list.id);
    await actions.delete([task.id]);
    await data.lists.deleteList(list.id);
    await container.read(listsProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 30));

    await actions.restore([task.id]);
    expect((await get(task.id)).listId, inboxListId);
  });

  test('delete forever and empty Trash', () async {
    final a = await add('a');
    final b = await add('b');
    await actions.delete([a.id, b.id]);
    await actions.deleteForever([a.id]);
    expect(await data.tasks.get(a.id), isNull);
    await actions.emptyTrash();
    expect(await data.tasks.get(b.id), isNull);
  });

  group('nesting', () {
    test('four levels deep and no further', () async {
      final root = await add('root');
      var parent = root;
      for (var level = 1; level <= 4; level++) {
        final child = await actions.addSubtask(parent, 'level $level');
        expect(child, isNotNull, reason: 'level $level');
        parent = child!;
      }
      expect(await actions.addSubtask(parent, 'level 5'), isNull);
    });

    test('indent under the row above, outdent back', () async {
      final a = await add('a');
      final b = await add('b');
      expect(await actions.indent(b.id, a.id), isTrue);
      expect((await get(b.id)).parentId, a.id);

      expect(await actions.outdent(b.id), isTrue);
      final back = await get(b.id);
      expect(back.parentId, isNull);
      expect(back.position, greaterThan(a.position));
    });

    test('indent refuses to exceed four levels or to make a cycle', () async {
      final chain = <Task>[await add('0')];
      for (var i = 1; i <= 4; i++) {
        chain.add((await actions.addSubtask(chain.last, '$i'))!);
      }
      final loose = await add('loose');
      // The deepest task is at level 4: nothing can go under it.
      expect(await actions.indent(loose.id, chain.last.id), isFalse);
      // A task with one level under it fits under level 2 (2+1+1 = 4)...
      final withChild = await add('with child');
      await actions.addSubtask(withChild, 'its child');
      expect(await actions.indent(withChild.id, chain[2].id), isTrue);
      // ...and a task cannot become a child of its own descendant.
      expect(await actions.indent(chain[0].id, chain[1].id), isFalse);
    });

    test('moving a parent to another list takes the subtree along', () async {
      final work = await data.lists.createList(name: 'Work');
      final parent = await add('Parent');
      final child = await add('Child', parent: parent.id);
      await actions.moveToList([parent.id], work);
      expect((await get(child.id)).listId, work.id);
      expect((await get(child.id)).parentId, parent.id);
    });

    test('moving only a subtask detaches it from its parent', () async {
      final work = await data.lists.createList(name: 'Work');
      final parent = await add('Parent');
      final child = await add('Child', parent: parent.id);
      await actions.moveToList([child.id], work);
      final moved = await get(child.id);
      expect(moved.listId, work.id);
      expect(moved.parentId, isNull);
    });
  });

  group('reordering', () {
    Future<List<String>> order() async {
      final items = await data.tasks.find(const TaskQuery(listId: inboxListId));
      return [for (final item in items) item.task.title];
    }

    test('between two neighbours, to the start and to the end', () async {
      final a = await add('a');
      final b = await add('b');
      final c = await add('c');

      await actions.reorder(
          taskId: c.id, parentId: null, sectionId: null, before: a, after: b);
      expect(await order(), ['a', 'c', 'b']);

      await actions.reorder(
          taskId: b.id, parentId: null, sectionId: null, after: a);
      expect(await order(), ['b', 'a', 'c']);

      await actions.reorder(
          taskId: b.id,
          parentId: null,
          sectionId: null,
          before: await get(c.id));
      expect(await order(), ['a', 'c', 'b']);

      await undo();
      expect(await order(), ['b', 'a', 'c']);
    });

    test('renumbers when the gap between neighbours runs out', () async {
      final a = await add('a');
      final b = await add('b');
      final c = await add('c');
      // Force a and b onto positions too close to halve.
      await data.tasks.update(b.id, TaskPatch(position: a.position + 1e-9));
      await actions.reorder(
        taskId: c.id,
        parentId: null,
        sectionId: null,
        before: await get(a.id),
        after: await get(b.id),
      );
      expect(await order(), ['a', 'c', 'b']);
      final positions = [
        for (final id in [a.id, c.id, b.id]) (await get(id)).position
      ];
      expect(positions[1] - positions[0], greaterThan(1));
      expect(positions[2] - positions[1], greaterThan(1));
    });

    test('dropping into a section moves subtasks with their parent', () async {
      final section = await data.lists.createSection(inboxListId, 'Later');
      final parent = await add('Parent');
      final child = await add('Child', parent: parent.id);
      await actions.reorder(
          taskId: parent.id, parentId: null, sectionId: section.id);
      expect((await get(parent.id)).sectionId, section.id);
      expect((await get(child.id)).sectionId, section.id);
    });
  });

  test('undo stack: nothing to undo, then most recent first', () async {
    expect(await undo(), isFalse);
    final a = await add('a');
    final b = await add('b');
    expect(await undo(), isTrue); // undoes adding b
    expect(await data.tasks.get(b.id), isNull);
    expect(await data.tasks.get(a.id), isNotNull);
  });

  test('typing edits save without flooding the undo stack', () async {
    final task = await add('Titl');
    await actions.rename(task.id, 'Title');
    await actions.setNotes(task.id, 'Some **notes**');
    final stored = await get(task.id);
    expect(stored.title, 'Title');
    expect(stored.notes, 'Some **notes**');
    // The only entry is still the add.
    await undo();
    expect(await data.tasks.get(task.id), isNull);
  });

  test('selection: toggle, range and clear', () {
    final selection = container.read(selectionProvider.notifier);
    selection.toggle('b');
    selection.selectRange('d', ['a', 'b', 'c', 'd', 'e']);
    expect(container.read(selectionProvider), {'b', 'c', 'd'});
    selection.toggle('c');
    expect(container.read(selectionProvider), {'b', 'd'});
    selection.clear();
    expect(container.read(selectionProvider), isEmpty);
  });
}
