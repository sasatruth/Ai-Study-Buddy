import 'package:cloud_firestore/cloud_firestore.dart';

class StudyconService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getStudyconPacks() {
    return _db
        .collection('studycon_packs')
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getStudyconLevels(String packId) {
    return _db
        .collection('studycon_levels')
        .where('packId', isEqualTo: packId)
        .snapshots();
  }

  Future<void> updateSelectedStudyconPack({
    required String userId,
    required String packId,
  }) async {
    await _db.collection('users').doc(userId).update({
      'selectedStudyconPackId': packId,
    });
  }

  Future<Map<String, dynamic>?> getCurrentStudycon({
    required String userId,
    required int totalMinutes,
  }) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    final packId = userDoc.data()?['selectedStudyconPackId'] ?? 'default';

    final levels = await _db
        .collection('studycon_levels')
        .where('packId', isEqualTo: packId)
        .get();

    final sortedLevels = levels.docs.toList()
      ..sort((a, b) {
        final aMinutes = a.data()['requiredMinutes'] ?? 0;
        final bMinutes = b.data()['requiredMinutes'] ?? 0;
        return aMinutes.compareTo(bMinutes);
      });

    Map<String, dynamic>? current;

    for (final doc in sortedLevels) {
      final data = doc.data();
      final requiredMinutes = data['requiredMinutes'] ?? 0;

      if (totalMinutes >= requiredMinutes) {
        current = data;
      }
    }

    return current;
  }
}