import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/fmt.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/notification_gateway.dart';
import '../../../core/providers.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/day.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_repository.dart';
import '../domain/reminder_planner.dart';

/// The device's time zone as a [WallClockZone]. Start-up provides the real
/// one; tests get UTC.
final wallClockZoneProvider = Provider<WallClockZone>((ref) => const _Utc());

class _Utc extends WallClockZone {
  const _Utc();

  @override
  DateTime instantOf(Day day, int minutes) =>
      DateTime.utc(day.year, day.month, day.day, 0, minutes);
}

/// Payloads carried by notifications.
abstract final class ReminderPayload {
  static const summary = 'summary';
  static String task(String id) => 'task:$id';

  static String? taskId(String payload) =>
      payload.startsWith('task:') ? payload.substring(5) : null;
}

abstract final class ReminderAction {
  static const complete = 'complete';
  static const snooze = 'snooze';
}

/// Keeps what the operating system has scheduled equal to what the
/// planner says should exist.
class ReminderScheduler {
  ReminderScheduler({
    required this.tasks,
    required this.gateway,
    required this.clock,
    required this.zone,
    required this.settings,
    required this.l10n,
    required this.fmt,
  });

  final TaskRepository tasks;
  final NotificationGateway gateway;
  final Clock clock;
  final WallClockZone Function() zone;
  final AppSettings Function() settings;
  final AppLocalizations Function() l10n;
  final Fmt Function() fmt;

  Future<void>? _running;
  bool _again = false;

  /// Re-plans and applies the difference. Calls while a sync is running
  /// fold into one more run after it.
  Future<void> sync() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final run = () async {
      try {
        do {
          _again = false;
          await _syncOnce();
        } while (_again);
      } finally {
        _running = null;
      }
    }();
    return _running = run;
  }

  Future<List<PlannedNotification>> plan() async {
    final candidates = await tasks.reminderCandidates();
    final reminders = await tasks.remindersFor([for (final t in candidates) t.id]);
    final byTask = <String, List<Reminder>>{};
    for (final r in reminders) {
      (byTask[r.taskId] ??= []).add(r);
    }
    final s = settings();
    return planReminders(
      tasks: [
        for (final t in candidates)
          PlannerTask(task: t, reminders: byTask[t.id] ?? const []),
      ],
      nowUtc: clock.nowUtc(),
      today: clock.today(),
      zone: zone(),
      settings: PlannerSettings(
        allDayReminderMinutes: s.allDayReminderMinutes,
        dailySummaryEnabled: s.dailySummaryEnabled,
        dailySummaryMinutes: s.dailySummaryMinutes,
      ),
    );
  }

  Future<void> _syncOnce() async {
    final planned = await plan();
    final wanted = {for (final p in planned) p.id: p};
    final pending = await gateway.pendingIds();
    for (final id in pending) {
      if (!wanted.containsKey(id)) await gateway.cancel(id);
    }
    for (final p in planned) {
      if (pending.contains(p.id)) continue;
      await gateway.schedule(notificationFor(p));
    }
  }

  /// The localised notification for [p]. Text is fixed at scheduling time,
  /// so a change of language re-plans (ids include nothing language-bound,
  /// hence [resync] cancels everything first).
  OsNotification notificationFor(PlannedNotification p) {
    final l = l10n();
    final f = fmt();
    switch (p.kind) {
      case PlannedKind.task:
        return OsNotification(
          id: p.id,
          channel: NotificationChannel.reminders,
          title: p.title,
          body: _when(p, l, f),
          payload: ReminderPayload.task(p.taskId!),
          fireAt: p.fireAt,
          actions: [
            OsAction(ReminderAction.complete, l.actionComplete),
            OsAction(ReminderAction.snooze, l.actionSnooze),
          ],
        );
      case PlannedKind.summary:
        final parts = [f.digits(l.summaryToday(p.todayCount))];
        if (p.overdueCount > 0) {
          parts.add(f.digits(l.summaryOverdue(p.overdueCount)));
        }
        return OsNotification(
          id: p.id,
          channel: NotificationChannel.summary,
          title: l.summaryTitle,
          body: f.list(parts),
          payload: ReminderPayload.summary,
          fireAt: p.fireAt,
        );
    }
  }

  String _when(PlannedNotification p, AppLocalizations l, Fmt f) {
    final due = p.dueDay;
    if (due == null) return '';
    final day = f.relativeDay(due, today: p.day);
    if (p.dueMinutes == null) return f.capitalise(day);
    final clock = f.time(p.dueMinutes!);
    if (due == p.day) return clock;
    return f.capitalise(l.reminderWhen(day, clock));
  }

  /// Cancels everything and schedules afresh: after a change of language,
  /// time zone or clock format, where ids stay the same but text changes.
  Future<void> resync() async {
    for (final id in await gateway.pendingIds()) {
      await gateway.cancel(id);
    }
    await sync();
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    tasks: ref.watch(taskRepositoryProvider),
    gateway: ref.watch(notificationGatewayProvider),
    clock: ref.watch(clockProvider),
    zone: () => ref.read(wallClockZoneProvider),
    settings: () => ref.read(settingsProvider),
    l10n: () => ref.read(l10nProvider),
    fmt: () => ref.read(fmtProvider),
  );
});

/// Watches everything a plan depends on and re-syncs, debounced. Kept alive
/// by the app for as long as it runs.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  Timer? debounce;
  void soon() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 400), scheduler.sync);
  }

  final sub = ref.watch(taskRepositoryProvider).watchReminderInputs().listen((_) => soon());
  ref.listen(
    settingsProvider.select((s) => (
          s.allDayReminderMinutes,
          s.dailySummaryEnabled,
          s.dailySummaryMinutes,
        )),
    (_, _) => soon(),
  );
  ref.listen(
    localeProfileProvider.select((p) => (p.language, p.use24Hour, p.persianDigits)),
    (_, _) {
      debounce?.cancel();
      scheduler.resync();
    },
  );
  ref.onDispose(() {
    debounce?.cancel();
    sub.cancel();
  });
  scheduler.sync();
});
