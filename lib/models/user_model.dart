class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final int totalStudyMinutes;
  final int streakCount;
  final String selectedThemeId;
  final String selectedStudyconPackId;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.totalStudyMinutes = 0,
    this.streakCount = 0,
    this.selectedThemeId = 'default',
    this.selectedStudyconPackId = 'default',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'totalStudyMinutes': totalStudyMinutes,
      'streakCount': streakCount,
      'selectedThemeId': selectedThemeId,
      'selectedStudyconPackId': selectedStudyconPackId,
      'createdAt': DateTime.now(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'user',
      totalStudyMinutes: map['totalStudyMinutes'] ?? 0,
      streakCount: map['streakCount'] ?? 0,
      selectedThemeId: map['selectedThemeId'] ?? 'default',
      selectedStudyconPackId: map['selectedStudyconPackId'] ?? 'default',
    );
  }
}