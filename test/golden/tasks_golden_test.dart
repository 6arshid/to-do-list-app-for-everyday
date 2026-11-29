import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// The demo "Work" list: the only user list outside a folder.
Future<String> workListId(WidgetTester tester, TestApp app) async {
  late String id;
  await tester.runAsync(() async {
    final lists = await app.data.lists.getLists();
    id = lists.firstWhere((l) => !l.isInbox && l.folderId == null).id;
  });
  return id;
}

/// The demo "Home" list: the first list inside the folder.
Future<String> homeListId(WidgetTester tester, TestApp app) async {
  late String id;
  await tester.runAsync(() async {
    final lists = await app.data.lists.getLists();
    id = lists.firstWhere((l) => l.folderId != null).id;
  });
  return id;
}

void main() {
  // A list with sections, a date on each row and a completed group.
  goldenScreen(
    'list',
    demo: true,
    setUp: (tester, config, app) async {
      final id = await workListId(tester, app);
      app.container.read(routerProvider).go(Routes.list(id));
    },
  );

  // A list whose tasks have subtasks, tags, priorities and notes.
  goldenScreen(
    'list_nested',
    demo: true,
    setUp: (tester, config, app) async {
      final id = await homeListId(tester, app);
      app.container.read(routerProvider).go(Routes.list(id));
    },
  );

  goldenScreen('lists_hub', demo: true, location: Routes.lists);

  // Task detail: the sheet on phones, the third pane on desktop.
  goldenScreen(
    'task_detail',
    demo: true,
    setUp: (tester, config, app) async {
      final homeId = await homeListId(tester, app);
      late String parcelId;
      await tester.runAsync(() async {
        final tasks = await app.data.tasks.find(TaskQuery(listId: homeId));
        parcelId = tasks.firstWhere((t) => t.task.notes.isNotEmpty).id;
      });
      app.container.read(routerProvider).go(Routes.list(homeId));
      await settle(tester);
      app.container.read(openTaskProvider.notifier).open(parcelId);
    },
  );

  goldenScreen('inbox', demo: true, location: Routes.inbox);

  goldenScreen('trash_empty', location: Routes.smart(SmartList.trash.name));
}
