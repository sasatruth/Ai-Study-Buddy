import 'package:cloud_firestore/cloud_firestore.dart';

class FlashcardModel {
  final String id;
  final String noteId;
  final String userId;
  final String question;
  final String answer;
  final bool isMemorized;
  final DateTime createdAt;

  FlashcardModel({
    required this.id,
    required this.noteId,
    required this.userId,
    required this.question,
    required this.answer,
    this.isMemorized = false,
    required this.createdAt,
  });

  factory FlashcardModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FlashcardModel(
      id: doc.id,
      noteId: data['noteId'] ?? '',
      userId: data['userId'] ?? '',
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
      isMemorized: data['isMemorized'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  factory FlashcardModel.fromMap(Map<String, dynamic> map) {
    return FlashcardModel(
      id: map['id'] ?? '',
      noteId: map['noteId'] ?? '',
      userId: map['userId'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      isMemorized: map['isMemorized'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'noteId': noteId,
      'userId': userId,
      'question': question,
      'answer': answer,
      'isMemorized': isMemorized,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  FlashcardModel copyWith({
    String? id,
    String? noteId,
    String? userId,
    String? question,
    String? answer,
    bool? isMemorized,
    DateTime? createdAt,
  }) {
    return FlashcardModel(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      userId: userId ?? this.userId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isMemorized: isMemorized ?? this.isMemorized,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}