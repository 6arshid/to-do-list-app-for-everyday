import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/settings_repository.dart';

/// Settings in the database, so backups carry them.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static Map<String, String> _toMap(List<SettingRow> rows) =>
      {for (final row in rows) row.key: row.value};

  @override
  Future<Map<String, String>> loadAll() async =>
      _toMap(await _db.select(_db.settingsEntries).get());

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.settingsEntries)..where((s) => s.key.equals(key)))
          .go();
      return;
    }
    await _db.into(_db.settingsEntries).insertOnConflictUpdate(
        SettingsEntriesCompanion.insert(
            key: key, value: value, updatedAt: _clock.nowUtc()));
  }

  @override
  Stream<Map<String, String>> watchAll() =>
      _db.select(_db.settingsEntries).watch().map(_toMap);
}
