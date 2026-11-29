import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/l10n/calendar/calendar_system.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/dates/presentation/date_picker.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

Future<void> _seedDentist(TestData data) => data.tasks
    .create(const TaskDraft(title: 'Dentist', listId: inboxListId));

Future<void> _seedRepeating(TestData data) => data.tasks.create(TaskDraft(
      title: 'Dentist',
      listId: inboxListId,
      dueDate: Day.fromDateTime(referenceNow),
      dueMinutes: 9 * 60,
      rrule: 'FREQ=DAILY',
    ));

Future<Task> dentist(WidgetTester tester, TestApp app) async {
  late Task task;
  await tester.runAsync(() async {
    final items = await app.data.tasks.find(const TaskQuery());
    task = items.firstWhere((item) => item.task.title == 'Dentist').task;
  });
  return task;
}

/// Opens the task's detail and, from its Date chip, the picker.
Future<void> openPicker(WidgetTester tester) async {
  await tester.tap(find.text('Dentist'));
  await settle(tester);
  await tester.tap(find.byKey(const ValueKey('detail-date')));
  await settle(tester);
}

Finder menuItem(int value) => find.byWidgetPredicate(
    (widget) => widget is PopupMenuItem<int> && widget.value == value);

void main() {
  testWidgets('Gregorian: pick a day and a weekly repeat', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await pumpApp(tester,
        const AppConfig(location: Routes.inbox, seed: _seedDentist));
    await openPicker(tester);
    expect(find.text('November 2026'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Monday 30 November'));
    await settle(tester);
    await tester.tap(find.text('Repeat'));
    await settle(tester);
    expect(find.text('Every week on Mon'), findsOneWidget);
    await tester.tap(menuItem(2));
    await settle(tester);
    expect(find.text('Every week on Mon'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('schedule-done')));
    await settle(tester);

    final task = await dentist(tester, app);
    expect(task.dueDate, const Day(2026, 11, 30));
    expect(task.dueMinutes, isNull);
    expect(task.rrule, 'FREQ=WEEKLY;BYDAY=MO');
    expect(task.seriesAnchor, const Day(2026, 11, 30));
    semantics.dispose();
  });

  testWidgets('Jalali: the grid is Azar 1405; a monthly repeat stays Jalali',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await pumpApp(
        tester,
        const AppConfig(
            language: AppLanguage.fa,
            location: Routes.inbox,
            seed: _seedDentist));
    await openPicker(tester);
    expect(find.text('آذر ۱۴۰۵'), findsOneWidget);

    // Monday 9 Azar is 30 November.
    await tester.tap(find.bySemanticsLabel('دوشنبه ۹ آذر'));
    await settle(tester);
    await tester.tap(find.text('تکرار'));
    await settle(tester);
    await tester.tap(menuItem(3));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('schedule-done')));
    await settle(tester);

    final task = await dentist(tester, app);
    expect(task.dueDate, const Day(2026, 11, 30));
    expect(task.rrule, 'FREQ=MONTHLY;BYMONTHDAY=9;WKST=SA');
    expect(task.repeatCalendar, CalendarKind.jalali);
    semantics.dispose();
  });

  testWidgets('the switch flips the grid to Gregorian and back',
      (tester) async {
    await pumpApp(
        tester,
        const AppConfig(
            language: AppLanguage.fa,
            location: Routes.inbox,
            seed: _seedDentist));
    await openPicker(tester);
    await tester.tap(find.text('میلادی'));
    await settle(tester);
    expect(find.text('نوامبر ۲۰۲۶'), findsOneWidget);
    await tester.tap(find.text('هجری خورشیدی'));
    await settle(tester);
    expect(find.text('آذر ۱۴۰۵'), findsOneWidget);
  });

  testWidgets('No date clears the date, the time and the repeat',
      (tester) async {
    final app = await pumpApp(tester,
        const AppConfig(location: Routes.inbox, seed: _seedRepeating));
    await openPicker(tester);
    expect(
        find.descendant(
            of: find.byType(SchedulePicker), matching: find.text('Every day')),
        findsOneWidget);
    await tester.tap(find.text('No date'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('schedule-done')));
    await settle(tester);

    final task = await dentist(tester, app);
    expect(task.dueDate, isNull);
    expect(task.dueMinutes, isNull);
    expect(task.rrule, isNull);
  });

  testWidgets('cancel leaves the task as it was', (tester) async {
    final app = await pumpApp(tester,
        const AppConfig(location: Routes.inbox, seed: _seedRepeating));
    await openPicker(tester);
    await tester.tap(find.text('No date'));
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    final task = await dentist(tester, app);
    expect(task.dueDate, Day.fromDateTime(referenceNow));
    expect(task.rrule, 'FREQ=DAILY');
  });
}
