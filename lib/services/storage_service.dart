import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // Task Methods
  Future<List<Task>> getTasks() async {
    final tasksJson = prefs.getString(AppConstants.keyTasks);
    if (tasksJson == null) return [];
    
    final List<dynamic> tasksList = jsonDecode(tasksJson);
    return tasksList.map((json) => Task.fromJson(json)).toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final tasksJson = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await prefs.setString(AppConstants.keyTasks, tasksJson);
  }

  // User Methods
  Future<User?> getUser() async {
    final userJson = prefs.getString(AppConstants.keyUser);
    if (userJson == null) return null;
    
    return User.fromJson(jsonDecode(userJson));
  }

  Future<void> saveUser(User user) async {
    final userJson = jsonEncode(user.toJson());
    await prefs.setString(AppConstants.keyUser, userJson);
  }

  Future<void> deleteUser() async {
    await prefs.remove(AppConstants.keyUser);
  }

  // Auth Methods
  Future<bool> isLoggedIn() async {
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    await prefs.setBool(AppConstants.keyIsLoggedIn, value);
  }

  // Settings Methods
  Future<bool> getNotificationsEnabled() async {
    return prefs.getBool(AppConstants.keyNotifications) ?? 
           AppConstants.defaultNotificationsEnabled;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await prefs.setBool(AppConstants.keyNotifications, value);
  }

  Future<bool> getDarkModeEnabled() async {
    return prefs.getBool(AppConstants.keyDarkMode) ?? 
           AppConstants.defaultDarkModeEnabled;
  }

  Future<void> setDarkModeEnabled(bool value) async {
    await prefs.setBool(AppConstants.keyDarkMode, value);
  }

  Future<bool> getRemindersEnabled() async {
    return prefs.getBool(AppConstants.keyReminders) ?? 
           AppConstants.defaultRemindersEnabled;
  }

  Future<void> setRemindersEnabled(bool value) async {
    await prefs.setBool(AppConstants.keyReminders, value);
  }

  // Clear all data
  Future<void> clearAll() async {
    await prefs.clear();
  }
}
