
import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/database_service.dart';

enum TaskFilter {
  all,
  pending,
  completed,
}

class TaskProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService.instance;

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;

  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => List.unmodifiable(_tasks);

  TaskFilter get filter => _filter;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get totalTasks => _tasks.length;

  int get completedTasks =>
      _tasks.where((task) => task.isCompleted).length;

  int get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).length;

  double get progress {
    if (_tasks.isEmpty) return 0;
    return completedTasks / totalTasks;
  }

  List<Task> get filteredTasks {
    switch (_filter) {
      case TaskFilter.pending:
        return _tasks
            .where((task) => !task.isCompleted)
            .toList();

      case TaskFilter.completed:
        return _tasks
            .where((task) => task.isCompleted)
            .toList();

      case TaskFilter.all:
        return List.unmodifiable(_tasks);
    }
  }

  // Memuat seluruh tugas dari SQLite.
  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final loadedTasks = await _database.getAllTasks();

      _tasks = loadedTasks;
      _sortTasks();
    } catch (e) {
      _setError('Gagal memuat tugas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan tugas baru.
  Future<void> addTask(Task task) async {
    _error = null;

    try {
      final id = await _database.insertTask(task);

      _tasks.add(task.copyWith(id: id));
      _sortTasks();

      notifyListeners();
    } catch (e) {
      _setError('Gagal menambahkan tugas: $e');
    }
  }

  // Memperbarui data tugas.
  Future<void> updateTask(Task task) async {
    _error = null;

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

  // Mengubah status selesai atau belum selesai.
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

  // Menghapus tugas berdasarkan ID.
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

  // Mengubah filter daftar tugas.
  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  // Menghapus pesan error.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Menyimpan pesan error dan memperbarui UI.
  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  // Mengurutkan tugas berdasarkan tanggal dan waktu.
  void _sortTasks() {
    _tasks.sort((a, b) {
      final dateComparison = a.date.compareTo(b.date);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return a.time.compareTo(b.time);
    });
  }
}
