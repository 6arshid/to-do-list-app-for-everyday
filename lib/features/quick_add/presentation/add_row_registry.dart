import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The desktop "Add a task" rows that exist right now, so that Ctrl+N can
/// focus the one in view. The shell holds the keyboard focus above every
/// screen, so a shortcut registered inside a screen would never hear it.
class AddRowRegistry {
  final _rows = <FocusNode, BuildContext>{};

  void add(FocusNode node, BuildContext context) => _rows[node] = context;

  void remove(FocusNode node) => _rows.remove(node);

  /// Focuses the add row of the screen in view: its branch is the active
  /// one and its page is on top. Returns false when there is none.
  bool focusVisible() {
    for (final MapEntry(key: node, value: context) in _rows.entries) {
      if (!context.mounted) continue;
      if (!TickerMode.getValuesNotifier(context).value.enabled) continue;
      final route = ModalRoute.of(context);
      if (route != null && !route.isCurrent) continue;
      node.requestFocus();
      return true;
    }
    return false;
  }
}

final addRowRegistryProvider = Provider<AddRowRegistry>((ref) => AddRowRegistry());
