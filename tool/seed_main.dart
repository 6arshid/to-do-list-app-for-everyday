// An alternative entry point that seeds the database and then starts the
// app. See tool/seeder/demo_seeder.dart for how to run it.
import 'dart:ui';

import 'package:everyday_todo/app/bootstrap.dart';
import 'package:everyday_todo/core/database/open_database.dart';
import 'package:everyday_todo/core/time/clock.dart';
import 'package:everyday_todo/features/lists/data/drift_list_repository.dart';
import 'package:everyday_todo/features/tags/data/drift_tag_repository.dart';
import 'package:everyday_todo/features/tasks/data/drift_task_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import 'seeder/demo_seeder.dart';

const _mode = String.fromEnvironment('SEED', defaultValue: 'demo');
const _language = String.fromEnvironment('SEED_LANG');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const clock = SystemClock();
  const uuid = Uuid();
  String newId() => uuid.v4();

  final database = openAppDatabase();
  final lists = DriftListRepository(database, clock, newId);
  await lists.ensureInbox('Inbox');
  final seeder = DemoSeeder(
    tasks: DriftTaskRepository(database, clock, newId),
    lists: lists,
    tags: DriftTagRepository(database, clock, newId),
    clock: clock,
  );
  if (_mode == 'bulk') {
    await seeder.seedBulk();
  } else {
    final language = _language.isEmpty
        ? PlatformDispatcher.instance.locale.languageCode
        : _language;
    await seeder.seedDemo(language);
  }
  await database.close();

  await bootstrap();
}
