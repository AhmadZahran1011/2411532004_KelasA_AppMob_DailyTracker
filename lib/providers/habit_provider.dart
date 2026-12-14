import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../services/database_service.dart';

class HabitProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService.instance;

  List<Habit> _habits = [];
  final Map<int, Set<String>> _completionDates = {};

  bool _isLoading = false;
  String? _error;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get error => _error;

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  int get completedToday {
    return _habits.where((habit) {
      return isCompletedToday(habit);
    }).length;
  }

  int get totalHabits => _habits.length;

  double get progress {
    if (_habits.isEmpty) return 0;
    return completedToday / totalHabits;
  }

  bool isCompletedToday(Habit habit) {
    if (habit.id == null) return false;

    return _completionDates[habit.id]?.contains(_dateKey(today)) ?? false;
  }

  Future<void> loadHabits() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _habits = await _database.getAllHabits();

      _completionDates.clear();

      final startDate = today.subtract(const Duration(days: 6));

      for (final habit in _habits) {
        if (habit.id == null) continue;

        _completionDates[habit.id!] =
            await _database.getHabitCompletionDates(
          habit.id!,
          startDate,
          today,
        );
      }
    } catch (e) {
      _error = 'Gagal memuat habit: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addHabit(Habit habit) async {
    await _database.insertHabit(habit);
    await loadHabits();
  }

  Future<void> updateHabit(Habit habit) async {
    await _database.updateHabit(habit);
    await loadHabits();
  }

  Future<void> deleteHabit(int id) async {
    await _database.deleteHabit(id);
    await loadHabits();
  }

  Future<void> toggleCompletion(Habit habit) async {
    if (habit.id == null) return;

    try {
      await _database.toggleHabitCompletion(habit.id!, today);
    } catch (e) {
      _error = 'Gagal memperbarui habit: $e';
      notifyListeners();
      return;
    }

    _error = null;

    final date = _dateKey(today);
    final dates = _completionDates.putIfAbsent(
      habit.id!,
      () => <String>{},
    );

    if (dates.contains(date)) {
      dates.remove(date);
    } else {
      dates.add(date);
    }

    notifyListeners();
  }

  int completedOnDate(DateTime date) {
    final key = _dateKey(date);

    return _habits.where((habit) {
      if (habit.id == null) return false;
      return _completionDates[habit.id]?.contains(key) ?? false;
    }).length;
  }

  List<DateTime> get lastSevenDays {
    return List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
  }
}