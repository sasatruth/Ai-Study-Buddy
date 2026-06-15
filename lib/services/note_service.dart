import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note_model.dart';
import '../models/flashcard_model.dart';

class NoteService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _notesCollection = 'notes';
  final String _flashcardsCollection = 'flashcards';

  Stream<List<NoteModel>> getNotes(String userId) {
    return _db
        .collection(_notesCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final notes = snapshot.docs.map((doc) {
        return NoteModel.fromMap(doc.id, doc.data());
      }).toList();

      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return notes;
    });
  }

  Stream<List<NoteModel>> getUserNotesStream(String userId) {
    return getNotes(userId);
  }

  Future<NoteModel?> getNoteById(String noteId) async {
    final doc = await _db.collection(_notesCollection).doc(noteId).get();

    if (!doc.exists || doc.data() == null) return null;

    return NoteModel.fromMap(doc.id, doc.data()!);
  }

  Future<NoteModel> createNote({
    required String userId,
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();

    final docRef = await _db.collection(_notesCollection).add({
      'userId': userId,
      'title': title,
      'content': content,
      'summary': '',
      'mindMap': null,
      'createdAt': now,
      'updatedAt': now,
    });

    final doc = await docRef.get();
    return NoteModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> addNote({
    required String userId,
    required String title,
    required String content,
  }) async {
    await createNote(
      userId: userId,
      title: title,
      content: content,
    );
  }

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String content,
  }) async {
    await _db.collection(_notesCollection).doc(noteId).update({
      'title': title,
      'content': content,
      'updatedAt': DateTime.now(),
    });
  }

  Future<void> saveSummary({
    required String noteId,
    required String summary,
  }) async {
    await updateSummary(
      noteId: noteId,
      summary: summary,
    );
  }

  Future<void> updateSummary({
    required String noteId,
    required String summary,
  }) async {
    await _db.collection(_notesCollection).doc(noteId).update({
      'summary': summary,
      'updatedAt': DateTime.now(),
    });
  }

  Future<void> saveMindMap({
    required String noteId,
    required Map<String, dynamic> mindMap,
  }) async {
    await _db.collection(_notesCollection).doc(noteId).update({
      'mindMap': mindMap,
      'updatedAt': DateTime.now(),
    });
  }

  Future<void> saveFlashcards({
    required String userId,
    required String noteId,
    required List<Map<String, String>> flashcards,
  }) async {
    final batch = _db.batch();

    final oldFlashcards = await _db
        .collection(_flashcardsCollection)
        .where('noteId', isEqualTo: noteId)
        .get();

    for (final doc in oldFlashcards.docs) {
      batch.delete(doc.reference);
    }

    final now = DateTime.now();

    for (final item in flashcards) {
      final ref = _db.collection(_flashcardsCollection).doc();

      batch.set(ref, {
        'userId': userId,
        'noteId': noteId,
        'question': item['question'] ?? '',
        'answer': item['answer'] ?? '',
        'createdAt': now,
      });
    }

    batch.update(_db.collection(_notesCollection).doc(noteId), {
      'updatedAt': DateTime.now(),
    });

    await batch.commit();
  }

  Stream<List<FlashcardModel>> getFlashcardsByNote(String noteId) {
  return _db
      .collection(_flashcardsCollection)
      .where('noteId', isEqualTo: noteId)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return FlashcardModel.fromMap(doc.data());
    }).toList();
  });
}

  Future<void> deleteNote(String noteId) async {
    await _db.collection(_notesCollection).doc(noteId).delete();

    final flashcards = await _db
        .collection(_flashcardsCollection)
        .where('noteId', isEqualTo: noteId)
        .get();

    final batch = _db.batch();

    for (final doc in flashcards.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  Future<List<NoteModel>> searchNotes({
    required String userId,
    required String query,
  }) async {
    final snapshot = await _db
        .collection(_notesCollection)
        .where('userId', isEqualTo: userId)
        .get();

    final lowerQuery = query.toLowerCase();

    return snapshot.docs
        .map((doc) => NoteModel.fromMap(doc.id, doc.data()))
        .where(
          (note) =>
              note.title.toLowerCase().contains(lowerQuery) ||
              note.content.toLowerCase().contains(lowerQuery),
        )
        .toList();
  }
}