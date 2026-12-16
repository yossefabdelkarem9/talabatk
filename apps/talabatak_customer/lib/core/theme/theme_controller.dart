import 'package:flutter/material.dart';

/// Session-scoped theme mode controller (light / dark / system).
///
/// A ChangeNotifier singleton picked up by [_AppView] in main.dart via
/// AnimatedBuilder; May be replaced later with persisted settings.
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  ThemeMode _mode = ThemeMode.dark;
  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  void toggle() {
    setMode(
      _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
