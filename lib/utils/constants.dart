class AppConstants {
  // App Info
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Organize Your Life, One Task at a Time';

  // Priority Levels
  static const String priorityHigh = 'High';
  static const String priorityMedium = 'Medium';
  static const String priorityLow = 'Low';
  
  static const List<String> priorities = [
    priorityHigh,
    priorityMedium,
    priorityLow,
  ];

  // Categories
  static const String categoryWork = 'Work';
  static const String categoryPersonal = 'Personal';
  static const String categoryEducation = 'Education';
  static const String categoryShopping = 'Shopping';
  static const String categoryHealth = 'Health';
  static const String categoryOther = 'Other';
  
  static const List<String> categories = [
    categoryWork,
    categoryPersonal,
    categoryEducation,
    categoryShopping,
    categoryHealth,
    categoryOther,
  ];

  // Tab Filters
  static const String filterAll = 'All Tasks';
  static const String filterToday = 'Today';
  static const String filterUpcoming = 'Upcoming';
  
  static const List<String> filters = [
    filterAll,
    filterToday,
    filterUpcoming,
  ];

  // Storage Keys
  static const String keyTasks = 'tasks';
  static const String keyUser = 'user';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyNotifications = 'notifications_enabled';
  static const String keyDarkMode = 'dark_mode_enabled';
  static const String keyReminders = 'reminders_enabled';

  // Settings Defaults
  static const bool defaultNotificationsEnabled = true;
  static const bool defaultDarkModeEnabled = false;
  static const bool defaultRemindersEnabled = true;
}
