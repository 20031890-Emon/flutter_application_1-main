import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  User? _user;
  bool _isLoggedIn = false;

  User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;

  AuthProvider() {
    checkAuthStatus();
  }

  // Check if user is logged in
  Future<void> checkAuthStatus() async {
    _isLoggedIn = await _storage.isLoggedIn();
    if (_isLoggedIn) {
      _user = await _storage.getUser();
    }
    notifyListeners();
  }

  // Sign up new user
  Future<bool> signUp(String fullName, String email, String password) async {
    try {
      // In a real app, you would validate and hash the password
      // For this prototype, we'll just create the user
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: fullName,
        email: email,
      );
      
      await _storage.saveUser(user);
      await _storage.setLoggedIn(true);
      
      _user = user;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Login user
  Future<bool> login(String email, String password) async {
    try {
      // Check if any user exists
      final user = await _storage.getUser();
      
      if (user != null && user.email.toLowerCase() == email.toLowerCase()) {
        // User exists with matching email - login successful
        await _storage.setLoggedIn(true);
        _user = user;
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      
      // No user found with this email
      return false;
    } catch (e) {
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    await _storage.setLoggedIn(false);
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // Update user profile
  Future<void> updateUser(User updatedUser) async {
    _user = updatedUser;
    await _storage.saveUser(updatedUser);
    notifyListeners();
  }

  // Update user stats (called when tasks are completed)
  Future<void> updateUserStats({
    int? completedTasks,
    int? streak,
    int? score,
  }) async {
    if (_user != null) {
      _user = _user!.copyWith(
        completedTasks: completedTasks ?? _user!.completedTasks,
        streak: streak ?? _user!.streak,
        score: score ?? _user!.score,
      );
      await _storage.saveUser(_user!);
      notifyListeners();
    }
  }

  // Get greeting based on time of day
  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }
}
