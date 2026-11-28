import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The desktop window: title, minimum size, remembered bounds, show and hide.
/// Android gets [NoopWindowService].
abstract class WindowService {
  /// Applies the title and minimum size, and restores [bounds] if given.
  Future<void> init({
    required String title,
    required Size minimumSize,
    Rect? bounds,
  });

  /// The window's current bounds on screen, or null where there is no window.
  Rect? get bounds;

  void show();

  void hide();

  void focus();

  bool get isVisible;

  /// Called when the user asks to close the window. Return false to keep it
  /// open (the caller hides it to the tray instead).
  set onCloseRequested(Future<bool> Function()? handler);

  /// Called after the window was moved or resized.
  set onBoundsChanged(void Function(Rect bounds)? handler);

  /// Closes the window for good, bypassing [onCloseRequested].
  void destroy();
}

class NoopWindowService implements WindowService {
  const NoopWindowService();

  @override
  Future<void> init({
    required String title,
    required Size minimumSize,
    Rect? bounds,
  }) async {}

  @override
  Rect? get bounds => null;

  @override
  void show() {}

  @override
  void hide() {}

  @override
  void focus() {}

  @override
  bool get isVisible => true;

  @override
  set onCloseRequested(Future<bool> Function()? handler) {}

  @override
  set onBoundsChanged(void Function(Rect bounds)? handler) {}

  @override
  void destroy() {}
}

final windowServiceProvider =
    Provider<WindowService>((ref) => const NoopWindowService());
