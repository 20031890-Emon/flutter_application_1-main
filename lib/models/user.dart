class User {
  final String id;
  final String fullName;
  final String email;
  final int completedTasks;
  final int streak;
  final int score;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    this.completedTasks = 0,
    this.streak = 0,
    this.score = 0,
  });

  // Convert User to Map for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'completedTasks': completedTasks,
      'streak': streak,
      'score': score,
    };
  }

  // Create User from Map
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullName: json['fullName'],
      email: json['email'],
      completedTasks: json['completedTasks'] ?? 0,
      streak: json['streak'] ?? 0,
      score: json['score'] ?? 0,
    );
  }

  // Create a copy with updated fields
  User copyWith({
    String? id,
    String? fullName,
    String? email,
    int? completedTasks,
    int? streak,
    int? score,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      completedTasks: completedTasks ?? this.completedTasks,
      streak: streak ?? this.streak,
      score: score ?? this.score,
    );
  }
}
