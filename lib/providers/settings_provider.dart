import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class SettingsProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  
  bool _notificationsEnabled = AppConstants.defaultNotificationsEnabled;
  bool _darkModeEnabled = AppConstants.defaultDarkModeEnabled;
  bool _remindersEnabled = AppConstants.defaultRemindersEnabled;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkModeEnabled => _darkModeEnabled;
  bool get remindersEnabled => _remindersEnabled;

  SettingsProvider() {
    loadSettings();
  }

  // Load settings from storage
  Future<void> loadSettings() async {
    _notificationsEnabled = await _storage.getNotificationsEnabled();
    _darkModeEnabled = await _storage.getDarkModeEnabled();
    _remindersEnabled = await _storage.getRemindersEnabled();
    notifyListeners();
  }

  // Toggle notifications
  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    await _storage.setNotificationsEnabled(_notificationsEnabled);
    notifyListeners();
  }

  // Toggle dark mode
  Future<void> toggleDarkMode() async {
    _darkModeEnabled = !_darkModeEnabled;
    await _storage.setDarkModeEnabled(_darkModeEnabled);
    notifyListeners();
  }

  // Toggle reminders
  Future<void> toggleReminders() async {
    _remindersEnabled = !_remindersEnabled;
    await _storage.setRemindersEnabled(_remindersEnabled);
    notifyListeners();
  }
}
