import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'auth_provider.dart';

class TaskProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  List<Task> _tasks = [];
  String _currentFilter = AppConstants.filterAll;
  AuthProvider? _authProvider;

  List<Task> get tasks => _getFilteredTasks();
  String get currentFilter => _currentFilter;

  TaskProvider() {
    loadTasks();
  }

  void setAuthProvider(AuthProvider authProvider) {
    _authProvider = authProvider;
  }

  // Load tasks from storage
  Future<void> loadTasks() async {
    _tasks = await _storage.getTasks();
    notifyListeners();
  }

  // Get filtered tasks based on current filter
  List<Task> _getFilteredTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    switch (_currentFilter) {
      case AppConstants.filterToday:
        return _tasks.where((task) {
          final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
          return taskDate == today;
        }).toList();
      
      case AppConstants.filterUpcoming:
        return _tasks.where((task) {
          final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
          return taskDate.isAfter(today);
        }).toList();
      
      case AppConstants.filterAll:
      default:
        return _tasks;
    }
  }

  // Set filter
  void setFilter(String filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  // Get task statistics
  int get totalTasks => _tasks.length;
  
  int get todayTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks.where((task) {
      final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      return taskDate == today;
    }).length;
  }
  
  int get pendingTasks => _tasks.where((task) => !task.isCompleted).length;
  
  int get completedTasks => _tasks.where((task) => task.isCompleted).length;

  int get streak {
    if (_tasks.isEmpty) return 0;
    final completed = _tasks.where((t) => t.isCompleted).toList();
    if (completed.isEmpty) return 0;
    // For prototype: count of all completed tasks
    return completed.length;
  }

  int get score {
    if (_tasks.isEmpty) return 0;
    final completedCount = _tasks.where((t) => t.isCompleted).length;
    return ((completedCount / _tasks.length) * 100).round();
  }

  // Add new task
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _storage.saveTasks(_tasks);
    await _updateUserStats();
    notifyListeners();
  }

  // Update task
  Future<void> updateTask(String taskId, Task updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _storage.saveTasks(_tasks);
      notifyListeners();
    }
  }

  // Toggle task completion
  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
      await _storage.saveTasks(_tasks);
      await _updateUserStats();
      notifyListeners();
    }
  }

  // Delete task
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _storage.saveTasks(_tasks);
    await _updateUserStats();
    notifyListeners();
  }

  // Get task by ID
  Task? getTaskById(String taskId) {
    try {
      return _tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  // Get tasks by category
  List<Task> getTasksByCategory(String category) {
    return _tasks.where((task) => task.category == category).toList();
  }

  // Update user stats helper method
  Future<void> _updateUserStats() async {
    if (_authProvider != null) {
      await _authProvider!.updateUserStats(
        completedTasks: completedTasks,
        streak: streak,
        score: score,
      );
    }
  }
}
