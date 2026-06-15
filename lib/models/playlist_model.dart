import 'package:cloud_firestore/cloud_firestore.dart';

class PlaylistModel {
  final String id;
  final String userId;
  final String title;
  final String youtubeUrl;
  final DateTime createdAt;

  PlaylistModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.youtubeUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'youtubeUrl': youtubeUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory PlaylistModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return PlaylistModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      youtubeUrl: map['youtubeUrl'] ?? '',
      createdAt: map['createdAt'] is Timestamp
        ? (map['createdAt'] as Timestamp).toDate()
        : DateTime.now(),
    );
  }
}