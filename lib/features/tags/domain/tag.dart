class Tag {
  const Tag({
    required this.id,
    required this.name,
    this.color = 'slate',
    required this.position,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;

  /// A `TileColor` name.
  final String color;
  final double position;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Tag copyWith({
    String? name,
    String? color,
    double? position,
    DateTime? updatedAt,
  }) =>
      Tag(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        position: position ?? this.position,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt,
      );
}

abstract class TagRepository {
  Stream<List<Tag>> watchTags();

  Future<List<Tag>> getTags();

  /// Returns the tag named [name] (compared without case or Persian letter
  /// variants), creating it when it does not exist.
  Future<Tag> findOrCreate(String name, {String? color});

  Future<void> saveTag(Tag tag);

  /// Deletes the tag and removes it from every task.
  Future<void> deleteTag(String id);

  /// Replaces the tags of [taskId] with [tagIds].
  Future<void> setTaskTags(String taskId, List<String> tagIds);

  Future<void> addTagToTasks(String tagId, List<String> taskIds);

  Future<void> removeTagFromTasks(String tagId, List<String> taskIds);

  Future<Map<String, List<String>>> tagIdsForTasks(List<String> taskIds);
}
