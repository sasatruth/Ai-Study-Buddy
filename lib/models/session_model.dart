class SessionModel {
  final String id;
  final String userId;
  final int studyMinutes;
  final int breakMinutes;
  final String? playlistUrl;
  final DateTime createdAt;

  SessionModel({
    required this.id,
    required this.userId,
    required this.studyMinutes,
    required this.breakMinutes,
    this.playlistUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'studyMinutes': studyMinutes,
      'breakMinutes': breakMinutes,
      'playlistUrl': playlistUrl,
      'createdAt': createdAt,
    };
  }
}