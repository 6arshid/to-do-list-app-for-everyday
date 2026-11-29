import '../../tasks/domain/task.dart' show Opt;

/// The Inbox is a list row with this well-known id. It cannot be deleted.
const inboxListId = 'inbox';

enum ListKind { regular, shopping }

enum ListViewMode { list, board }

enum SortMode { manual, dueDate, priority, title, created }

enum GroupMode { none, section, dueDate, priority, tag, list }

class Folder {
  const Folder({
    required this.id,
    required this.name,
    required this.position,
    this.collapsed = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final double position;
  final bool collapsed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Folder copyWith({
    String? name,
    double? position,
    bool? collapsed,
    DateTime? updatedAt,
  }) =>
      Folder(
        id: id,
        name: name ?? this.name,
        position: position ?? this.position,
        collapsed: collapsed ?? this.collapsed,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt,
      );
}

class TaskList {
  const TaskList({
    required this.id,
    required this.name,
    this.color = 'firoozeh',
    this.emoji,
    this.folderId,
    required this.position,
    this.kind = ListKind.regular,
    this.viewMode = ListViewMode.list,
    this.sortMode = SortMode.manual,
    this.groupMode = GroupMode.section,
    this.showCompleted = true,
    this.pinned = false,
    this.archived = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;

  /// A `TileColor` name.
  final String color;
  final String? emoji;
  final String? folderId;
  final double position;
  final ListKind kind;
  final ListViewMode viewMode;
  final SortMode sortMode;
  final GroupMode groupMode;
  final bool showCompleted;
  final bool pinned;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isInbox => id == inboxListId;

  TaskList copyWith({
    String? name,
    String? color,
    Opt<String?>? emoji,
    Opt<String?>? folderId,
    double? position,
    ListKind? kind,
    ListViewMode? viewMode,
    SortMode? sortMode,
    GroupMode? groupMode,
    bool? showCompleted,
    bool? pinned,
    bool? archived,
    DateTime? updatedAt,
  }) =>
      TaskList(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        emoji: emoji == null ? this.emoji : emoji.value,
        folderId: folderId == null ? this.folderId : folderId.value,
        position: position ?? this.position,
        kind: kind ?? this.kind,
        viewMode: viewMode ?? this.viewMode,
        sortMode: sortMode ?? this.sortMode,
        groupMode: groupMode ?? this.groupMode,
        showCompleted: showCompleted ?? this.showCompleted,
        pinned: pinned ?? this.pinned,
        archived: archived ?? this.archived,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt,
      );
}

class Section {
  const Section({
    required this.id,
    required this.listId,
    required this.name,
    required this.position,
    this.collapsed = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String listId;
  final String name;
  final double position;
  final bool collapsed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Section copyWith({
    String? name,
    double? position,
    bool? collapsed,
    DateTime? updatedAt,
  }) =>
      Section(
        id: id,
        listId: listId,
        name: name ?? this.name,
        position: position ?? this.position,
        collapsed: collapsed ?? this.collapsed,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt,
      );
}

/// The built-in views that gather tasks across lists.
enum SmartList {
  today,
  tomorrow,
  next7Days,
  all,
  completed,
  wontDo,
  trash;

  static SmartList? parse(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
