import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'tasks_golden_test.dart' show homeListId;

/// The sentence typed into quick add in each language: a date, a time and
/// a tag, so every kind of highlight shows.
String sentenceFor(AppLanguage language) => switch (language) {
      AppLanguage.en => 'Buy milk tomorrow 5pm #home !1',
      AppLanguage.fa => 'خرید نان فردا ساعت ۸ صبح #خانه',
      AppLanguage.da => 'Ring til tandlægen i morgen kl. 9 !2',
    };

void main() {
  // Today: overdue, timed and all-day tasks, the Day Arc at 1 of 4, and
  // the collapsed Completed group.
  goldenScreen('today', demo: true, location: Routes.today);

  // Upcoming: the week strip and the agenda with empty days.
  goldenScreen('upcoming', demo: true, location: Routes.upcoming);

  // Quick add with a sentence typed: highlights and chips. The composer
  // sheet on phones, the inline row on desktop.
  goldenScreen(
    'quick_add',
    demo: true,
    location: Routes.today,
    setUp: (tester, config, app) async {
      if (config.isDesktop) {
        await tester.tap(find.byKey(const ValueKey('quick-add-field')));
      } else {
        await tester.tap(find.byType(FloatingActionButton));
      }
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('quick-add-field')),
          sentenceFor(config.language));
    },
  );

  // The date picker over a task's detail, in the user's calendar: Jalali
  // in Persian, Gregorian otherwise.
  goldenScreen(
    'date_picker',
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
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('detail-date')));
    },
  );
}
