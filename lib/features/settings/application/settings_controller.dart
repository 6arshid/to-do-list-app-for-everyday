import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// Overridden at start-up with the database-backed repository.
final settingsRepositoryProvider = Provider<SettingsRepository>(
    (ref) => MemorySettingsRepository());

/// The settings read before the first frame, so the app never flashes the
/// wrong language or theme. Overridden at start-up.
final initialSettingsProvider =
    Provider<Map<String, String>>((ref) => const {});

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  int _pendingWrites = 0;

  @override
  AppSettings build() {
    final repository = ref.watch(settingsRepositoryProvider);
    final subscription = repository.watchAll().listen((values) {
      // While our own writes are in flight the store lags behind the state;
      // its echo must not undo a newer change (a slider being dragged).
      if (_pendingWrites > 0) return;
      state = AppSettings(Map.unmodifiable(values));
    });
    ref.onDispose(subscription.cancel);
    return AppSettings(Map.unmodifiable(ref.watch(initialSettingsProvider)));
  }

  /// Applies the change at once and persists it. Null removes the key, which
  /// returns the setting to its default.
  Future<void> set(String key, String? value) async {
    if (state.string(key) == value) return;
    state = state.withValue(key, value);
    _pendingWrites++;
    try {
      await ref.read(settingsRepositoryProvider).write(key, value);
    } finally {
      _pendingWrites--;
    }
  }

  Future<void> setBool(String key, bool? value) =>
      set(key, value == null ? null : (value ? '1' : '0'));

  Future<void> setEnum(String key, Enum? value) => set(key, value?.name);

  Future<void> setInt(String key, int? value) => set(key, value?.toString());

  Future<void> setDouble(String key, double? value) =>
      set(key, value?.toString());
}
