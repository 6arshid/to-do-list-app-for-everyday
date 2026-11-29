import '../../../core/time/day.dart';
import '../../tasks/domain/task.dart';

/// What the place a task is added from already says about it: adding from
/// Today sets the date to today; adding inside a list, section, tag page or
/// calendar day pre-fills that value.
class AddContext {
  const AddContext({
    this.listId,
    this.sectionId,
    this.parentId,
    this.dueDate,
    this.tagIds = const [],
    this.priority = Priority.none,
  });

  final String? listId;
  final String? sectionId;
  final String? parentId;
  final Day? dueDate;
  final List<String> tagIds;
  final Priority priority;

  AddContext copyWith({String? sectionId}) => AddContext(
        listId: listId,
        sectionId: sectionId ?? this.sectionId,
        parentId: parentId,
        dueDate: dueDate,
        tagIds: tagIds,
        priority: priority,
      );
}
