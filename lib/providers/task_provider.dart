
import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/database_service.dart';

enum TaskFilter {
  all,
  pending,
  completed,
}

enum TaskSort {
  nearest,
  latest,
  nameAscending,
  nameDescending,
}

class TaskProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService.instance;

  List<Task> _tasks = [];

  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.nearest;

  String _searchQuery = '';

  bool _isLoading = false;
  String? _error;

  // =========================
  // GETTERS
  // =========================

  List<Task> get tasks => List.unmodifiable(_tasks);

  TaskFilter get filter => _filter;

  TaskSort get sort => _sort;

  String get searchQuery => _searchQuery;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get totalTasks => _tasks.length;

  int get completedTasks =>
      _tasks.where((task) => task.isCompleted).length;

  int get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).length;

  int get overdueTasks =>
      _tasks.where((task) => task.isOverdue).length;

  int get todayTasks =>
      _tasks.where((task) => task.isToday).length;

  int get upcomingTasks =>
      _tasks.where((task) => task.isUpcoming).length;

  int get completedTodayTasks =>
      _tasks.where(
        (task) => task.isToday && task.isCompleted,
      ).length;

  double get progress {
    if (_tasks.isEmpty) return 0;
    return completedTasks / totalTasks;
  }

  double get todayProgress {
    if (todayTasks == 0) return 0;
    return completedTodayTasks / todayTasks;
  }

  List<Task> get todayTaskList =>
      _tasks.where((task) => task.isToday).toList();

  List<Task> get upcomingTaskList =>
      _tasks.where((task) => task.isUpcoming).toList();

  List<Task> get overdueTaskList =>
      _tasks.where((task) => task.isOverdue).toList();

  // =========================
  // FILTER, SEARCH & SORT
  // =========================

  List<Task> get filteredTasks {
    List<Task> result = List<Task>.from(_tasks);

    // Filter berdasarkan status tugas.
    switch (_filter) {
      case TaskFilter.pending:
        result = result
            .where((task) => !task.isCompleted)
            .toList();
        break;

      case TaskFilter.completed:
        result = result
            .where((task) => task.isCompleted)
            .toList();
        break;

      case TaskFilter.all:
        break;
    }

    // Pencarian berdasarkan judul dan deskripsi.
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();

      result = result.where((task) {
        final title = task.title.toLowerCase();
        final description = task.description.toLowerCase();

        return title.contains(query) ||
            description.contains(query);
      }).toList();
    }

    // Pengurutan tugas.
    switch (_sort) {
      case TaskSort.nearest:
        result.sort((a, b) {
          return a.scheduledDateTime.compareTo(
            b.scheduledDateTime,
          );
        });
        break;

      case TaskSort.latest:
        result.sort((a, b) {
          return b.scheduledDateTime.compareTo(
            a.scheduledDateTime,
          );
        });
        break;

      case TaskSort.nameAscending:
        result.sort((a, b) {
          return a.title.toLowerCase().compareTo(
            b.title.toLowerCase(),
          );
        });
        break;

      case TaskSort.nameDescending:
        result.sort((a, b) {
          return b.title.toLowerCase().compareTo(
            a.title.toLowerCase(),
          );
        });
        break;
    }

    return result;
  }

  // =========================
  // SEARCH & SORT METHODS
  // =========================

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSort(TaskSort sort) {
    _sort = sort;
    notifyListeners();
  }

  // =========================
  // LOAD TASKS
  // =========================

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _database.getAllTasks();
      _sortTasks();
    } catch (e) {
      _setError('Gagal memuat tugas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =========================
  // ADD TASK
  // =========================

  Future<void> addTask(Task task) async {
    _error = null;

    if (!task.isValid) {
      _setError('Data tugas tidak valid.');
      return;
    }

    try {
      final id = await _database.insertTask(task);

      _tasks.add(task.copyWith(id: id));

      _sortTasks();
      notifyListeners();
    } catch (e) {
      _setError('Gagal menambahkan tugas: $e');
    }
  }

  // =========================
  // UPDATE TASK
  // =========================

  Future<void> updateTask(Task task) async {
    _error = null;

    if (!task.isValid) {
      _setError('Data tugas tidak valid.');
      return;
    }

    try {
      await _database.updateTask(task);

      final index = _tasks.indexWhere(
        (item) => item.id == task.id,
      );

      if (index != -1) {
        _tasks[index] = task;
        _sortTasks();
      }

      notifyListeners();
    } catch (e) {
      _setError('Gagal memperbarui tugas: $e');
    }
  }

  // =========================
  // TOGGLE TASK
  // =========================

  Future<void> toggleTask(int id) async {
    final index = _tasks.indexWhere(
      (task) => task.id == id,
    );

    if (index == -1) return;

    final updatedTask = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );

    await updateTask(updatedTask);
  }

  // =========================
  // DELETE TASK
  // =========================

  Future<void> deleteTask(int id) async {
    _error = null;

    try {
      await _database.deleteTask(id);

      _tasks.removeWhere((task) => task.id == id);

      notifyListeners();
    } catch (e) {
      _setError('Gagal menghapus tugas: $e');
    }
  }

  // =========================
  // FILTER METHODS
  // =========================

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  // =========================
  // ERROR HANDLING
  // =========================

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  // =========================
  // DEFAULT TASK SORTING
  // =========================

  void _sortTasks() {
    _tasks.sort((a, b) {
      return a.scheduledDateTime.compareTo(
        b.scheduledDateTime,
      );
    });
  }
}
