import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One reversible change: what to tell the user and how to take it back.
class UndoEntry {
  UndoEntry({required this.message, required this.undo, this.silent = false});

  /// Shown in the snackbar next to "Undo".
  final String message;

  final Future<void> Function() undo;

  /// Recorded for Ctrl+Z but not announced (drag reorders, typing).
  final bool silent;
}

/// The app's one small undo stack. Every state-changing quick action pushes
/// an entry; the snackbar's Undo button and Ctrl+Z both pop it.
class UndoStack extends Notifier<UndoEntry?> {
  static const _capacity = 50;

  final _entries = <UndoEntry>[];

  /// The state is the most recently pushed entry, so a listener can announce
  /// it; it goes back to null once that entry is undone.
  @override
  UndoEntry? build() => null;

  bool get canUndo => _entries.isNotEmpty;

  void push(UndoEntry entry) {
    _entries.add(entry);
    if (_entries.length > _capacity) _entries.removeAt(0);
    state = entry;
  }

  /// Reverts the latest change. Returns false when there is nothing to undo.
  Future<bool> undo() async {
    if (_entries.isEmpty) return false;
    final entry = _entries.removeLast();
    if (identical(state, entry)) state = null;
    await entry.undo();
    return true;
  }

  /// Reverts [entry] if it is still the latest change.
  Future<bool> undoEntry(UndoEntry entry) async {
    if (_entries.isEmpty || !identical(_entries.last, entry)) return false;
    return undo();
  }

  void clear() {
    _entries.clear();
    state = null;
  }
}

final undoStackProvider =
    NotifierProvider<UndoStack, UndoEntry?>(UndoStack.new);
