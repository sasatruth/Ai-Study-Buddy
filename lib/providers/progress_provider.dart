import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProgressProvider extends ChangeNotifier {
  int totalStudyMinutes = 0;
  int todayStudyMinutes = 0;
  int totalSessions = 0;
  bool isLoading = false;

  Future<void> loadProgress(String userId) async {
    isLoading = true;
    notifyListeners();

    final sessions = await FirebaseFirestore.instance
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .get();

    int total = 0;
    int today = 0;

    final now = DateTime.now();

    for (final doc in sessions.docs) {
      final data = doc.data();
      final minutes = data['studyMinutes'] ?? 0;
      final createdAt = data['createdAt']?.toDate() ?? DateTime.now();

      total += minutes as int;

      if (createdAt.year == now.year &&
          createdAt.month == now.month &&
          createdAt.day == now.day) {
        today += minutes;
      }
    }

    totalStudyMinutes = total;
    todayStudyMinutes = today;
    totalSessions = sessions.docs.length;

    isLoading = false;
    notifyListeners();
  }
}