import 'task_list.dart';

/// Folders, lists and sections.
abstract class ListRepository {
  /// Lists that are not deleted, archived ones included, in manual order.
  Stream<List<TaskList>> watchLists();

  Stream<List<Folder>> watchFolders();

  Stream<List<Section>> watchSections(String listId);

  /// Every section of every list, for views that span lists.
  Stream<List<Section>> watchAllSections();

  Future<List<TaskList>> getLists();

  Future<TaskList?> getList(String id);

  Future<List<Section>> getSections(String listId);

  /// Creates the Inbox row if it is missing. Safe to call at every start.
  Future<void> ensureInbox(String name);

  Future<TaskList> createList({
    required String name,
    String color = 'firoozeh',
    String? emoji,
    String? folderId,
    ListKind kind = ListKind.regular,
    String? id,
  });

  /// Writes [list] as it is (rename, colour, view settings, archive, pin).
  Future<void> saveList(TaskList list);

  /// Soft-deletes the list and moves its tasks to Trash. The Inbox is refused.
  Future<void> deleteList(String id);

  Future<void> restoreList(String id);

  /// Copies the list with its sections and open tasks. Returns the new list.
  Future<TaskList> duplicateList(String id, String newName);

  Future<Folder> createFolder(String name);

  Future<void> saveFolder(Folder folder);

  /// Deletes the folder and leaves its lists at the top level.
  Future<void> deleteFolder(String id);

  Future<Section> createSection(String listId, String name, {double? position});

  Future<void> saveSection(Section section);

  /// Deletes the section and leaves its tasks in the list without a section.
  Future<void> deleteSection(String id);
}
