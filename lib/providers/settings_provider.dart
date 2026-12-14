import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _darkModeKey = 'pref_dark_mode';
  static const String _notificationsEnabledKey = 'pref_notifications_enabled';
  static const String _taskReminderKey = 'pref_task_reminder';
  static const String _habitReminderKey = 'pref_habit_reminder';

  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _taskReminder = true;
  bool _habitReminder = true;
  bool _isLoaded = false;

  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get taskReminder => _taskReminder;
  bool get habitReminder => _habitReminder;
  bool get isLoaded => _isLoaded;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
    _taskReminder = prefs.getBool(_taskReminderKey) ?? true;
    _habitReminder = prefs.getBool(_habitReminderKey) ?? true;
    _isLoaded = true;

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, value);
  }

  Future<void> setTaskReminder(bool value) async {
    if (_taskReminder == value) return;
    _taskReminder = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_taskReminderKey, value);
  }

  Future<void> setHabitReminder(bool value) async {
    if (_habitReminder == value) return;
    _habitReminder = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_habitReminderKey, value);
  }
}
