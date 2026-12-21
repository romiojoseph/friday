import 'package:window_manager/window_manager.dart';

Window? _appWindow;

/// Returns the app's shared main [Window] instance.
///
/// On Windows the current window is the active one, which the runner window
/// is not while it is still hidden at startup. Fall back to the first known
/// window so every caller talks to the same native window.
Window? getAppWindow() {
  final cached = _appWindow;
  if (cached != null) return cached;

  final manager = WindowManager.instance;
  final current = manager.getCurrent();
  if (current != null) {
    _appWindow = current;
    return current;
  }

  final windows = manager.getAll();
  if (windows.isEmpty) return null;
  _appWindow = windows.first;
  return _appWindow;
}
