import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';
import '../utils/window_utils.dart';

class WindowService {
  WindowService._();

  static Future<void> initialize() async {
    if (!Platform.isWindows) return;
    try {
      final window = getAppWindow();
      if (window == null) return;
      window.title = 'Friday - Desktop Backup Manager';
      window.titleBarStyle = TitleBarStyle.hidden;
      window.isWindowControlButtonsVisible = false;
      window.minimumSize = const Size(800, 600).toNative();
      window.setSize(const Size(1280, 800).toNative(), false);
      window.center();
      window.maximize();
      window.show();
      if (!window.isMaximized) {
        window.maximize();
      }
      window.focus();
    } catch (_) {}
  }
}
