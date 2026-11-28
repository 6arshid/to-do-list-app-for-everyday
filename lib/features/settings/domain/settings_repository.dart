/// Persists settings as key/value strings. The database implementation makes
/// backups carry them; the in-memory one serves tests and golden images.
abstract class SettingsRepository {
  Future<Map<String, String>> loadAll();

  /// Writes [value], or removes the key when it is null.
  Future<void> write(String key, String? value);

  /// Emits the full map whenever something outside the app's own controller
  /// changes it (a restore, or a background isolate).
  Stream<Map<String, String>> watchAll();
}

class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([Map<String, String>? initial])
      : _values = {...?initial};

  final Map<String, String> _values;

  @override
  Future<Map<String, String>> loadAll() async => Map.of(_values);

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Stream<Map<String, String>> watchAll() => const Stream.empty();
}
