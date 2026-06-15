import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final String? summary;
  final List<Map<String, String>> flashcards;
  final Map<String, dynamic>? mindMap;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.summary,
    this.flashcards = const [],
    this.mindMap,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return NoteModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      summary: data['summary'],
      flashcards: List<Map<String, String>>.from(
        (data['flashcards'] ?? []).map(
          (e) => Map<String, String>.from(e),
        ),
      ),
      mindMap: data['mindMap'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory NoteModel.fromMap(String id, Map<String, dynamic> map) {
    return NoteModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      summary: map['summary'],
      flashcards: List<Map<String, String>>.from(
        (map['flashcards'] ?? []).map(
          (e) => Map<String, String>.from(e),
        ),
      ),
      mindMap: map['mindMap'],
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: map['updatedAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'summary': summary,
      'flashcards': flashcards,
      'mindMap': mindMap,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  NoteModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    String? summary,
    List<Map<String, String>>? flashcards,
    Map<String, dynamic>? mindMap,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      flashcards: flashcards ?? this.flashcards,
      mindMap: mindMap ?? this.mindMap,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}