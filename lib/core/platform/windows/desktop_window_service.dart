import 'dart:ui';

import 'package:window_manager/window_manager.dart';

import '../window_service.dart';

/// The Windows window, driven through window_manager's native API.
class DesktopWindowService implements WindowService {
  Window? _window;
  Future<bool> Function()? _closeHandler;
  void Function(Rect bounds)? _boundsHandler;
  bool _destroying = false;

  @override
  Future<void> init({
    required String title,
    required Size minimumSize,
    Rect? bounds,
  }) async {
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;
    _window = window;
    window.title = title;
    window.minimumSize = minimumSize.toNative();
    if (bounds != null &&
        bounds.width >= minimumSize.width &&
        bounds.height >= minimumSize.height) {
      window.bounds = bounds.toNative();
    }
    window.addListener(_onEvent);
  }

  Future<void> _onEvent(WindowEvent event) async {
    final window = _window;
    if (window == null) return;
    switch (event) {
      case WindowCloseRequestedEvent():
        if (_destroying) return;
        final handler = _closeHandler;
        if (handler != null && !await handler()) event.request.cancel();
      case WindowResizedEvent() || WindowMovedEvent():
        if (!window.isMinimized && !window.isMaximized) {
          _boundsHandler?.call(window.bounds.toRect());
        }
      default:
        break;
    }
  }

  @override
  Rect? get bounds => _window?.bounds.toRect();

  @override
  void show() {
    final window = _window;
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
  }

  @override
  void hide() => _window?.hide();

  @override
  void focus() => _window?.focus();

  @override
  bool get isVisible => _window?.isVisible ?? true;

  @override
  set onCloseRequested(Future<bool> Function()? handler) =>
      _closeHandler = handler;

  @override
  set onBoundsChanged(void Function(Rect bounds)? handler) =>
      _boundsHandler = handler;

  @override
  void destroy() {
    _destroying = true;
    _window?.close();
  }
}
