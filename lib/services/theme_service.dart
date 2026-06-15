import 'package:cloud_firestore/cloud_firestore.dart';

class ThemeService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getThemes() {
    return _db
        .collection('themes')
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  Future<void> updateSelectedTheme({
    required String userId,
    required String themeId,
  }) async {
    await _db.collection('users').doc(userId).update({
      'selectedThemeId': themeId,
    });
  }

  Future<Map<String, dynamic>?> getUserTheme(String userId) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    final selectedThemeId = userDoc.data()?['selectedThemeId'] ?? 'default';

    final themeDoc = await _db.collection('themes').doc(selectedThemeId).get();

    if (!themeDoc.exists) return null;

    return themeDoc.data();
  }
}