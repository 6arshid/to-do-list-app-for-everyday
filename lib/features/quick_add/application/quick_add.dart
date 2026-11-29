import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../lists/domain/task_list.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/application/task_actions.dart';
import '../../tasks/application/task_providers.dart';
import '../../tasks/domain/task.dart';
import 'add_context.dart';

final quickAddProvider = Provider<QuickAdd>(QuickAdd.new);

/// Turns what was typed into a saved task, filling in what the context and
/// the settings imply.
class QuickAdd {
  QuickAdd(this._ref);

  final Ref _ref;

  /// The list new tasks go to when the context names none: the default list
  /// from settings if it still exists, otherwise the Inbox.
  String defaultListId() {
    final settings = _ref.read(settingsProvider);
    final wanted = settings.defaultListId;
    final lists = _ref.read(listsByIdProvider);
    if (wanted != null && lists[wanted] != null && !lists[wanted]!.archived) {
      return wanted;
    }
    return inboxListId;
  }

  /// The draft for [title] in [context], before any recognition.
  TaskDraft draftFor(String title, AddContext context) {
    final settings = _ref.read(settingsProvider);
    final today = _ref.read(todayProvider);
    final dueDate = context.dueDate ??
        switch (settings.defaultDate) {
          DefaultDateSetting.today => today,
          DefaultDateSetting.tomorrow => today.addDays(1),
          DefaultDateSetting.none => null,
        };
    return TaskDraft(
      title: title.trim(),
      listId: context.listId ?? defaultListId(),
      sectionId: context.sectionId,
      parentId: context.parentId,
      dueDate: dueDate,
      tagIds: context.tagIds,
      priority: context.priority,
    );
  }

  /// Adds a task from plain text. Returns null when the text is blank.
  Future<Task?> addPlain(String text, AddContext context) async {
    if (text.trim().isEmpty) return null;
    return _ref.read(taskActionsProvider).add(draftFor(text, context));
  }
}
