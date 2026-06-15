import 'package:cloud_firestore/cloud_firestore.dart';

class SessionService {
  final _db = FirebaseFirestore.instance;

  Future<void> saveSession({
    required String userId,
    required int studyMinutes,
    required int breakMinutes,
    String? playlistUrl,
  }) async {
    await _db.collection('sessions').add({
      'userId': userId,
      'studyMinutes': studyMinutes,
      'breakMinutes': breakMinutes,
      'playlistUrl': playlistUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('users').doc(userId).set({
      'totalStudyMinutes': FieldValue.increment(studyMinutes),
    }, SetOptions(merge: true));
  }
}