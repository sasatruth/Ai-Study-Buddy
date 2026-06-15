import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/playlist_model.dart';

class PlaylistService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<PlaylistModel>> getUserPlaylists(String userId) {
    return _db
        .collection('playlists')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final playlists = snapshot.docs.map((doc) {
        return PlaylistModel.fromMap(doc.id, doc.data());
      }).toList();

      playlists.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return playlists;
    });
  }

  Stream<List<PlaylistModel>> getAdminPlaylists() {
    return _db
        .collection('admin_playlists')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return PlaylistModel(
          id: doc.id,
          userId: 'admin',
          title: data['title'] ?? '',
          youtubeUrl: data['youtubeUrl'] ?? '',
          createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
        );
      }).toList();
    });
  }

  Future<void> addPlaylist({
    required String userId,
    required String title,
    required String youtubeUrl,
  }) async {
    await _db.collection('playlists').add({
      'userId': userId,
      'title': title,
      'youtubeUrl': youtubeUrl,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> deletePlaylist(String playlistId) async {
    await _db.collection('playlists').doc(playlistId).delete();
  }
}