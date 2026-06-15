import 'package:flutter/material.dart';
import '../utils/studycon_helper.dart';
import '../services/studycon_service.dart';

class StudyconProvider extends ChangeNotifier {
  String icon = '🌱';
  String levelName = 'Beginner Learner';
  bool isLoading = false;

  Future<void> loadStudycon({
    required String userId,
    required int totalMinutes,
  }) async {
    isLoading = true;
    notifyListeners();

    final result = await StudyconService().getCurrentStudycon(
      userId: userId,
      totalMinutes: totalMinutes,
    );

    if (result != null) {
      icon = result['icon'] ?? StudyconHelper.getDefaultIcon(totalMinutes);
      levelName =
          result['levelName'] ?? StudyconHelper.getDefaultLevelName(totalMinutes);
    } else {
      icon = StudyconHelper.getDefaultIcon(totalMinutes);
      levelName = StudyconHelper.getDefaultLevelName(totalMinutes);
    }

    isLoading = false;
    notifyListeners();
  }
}