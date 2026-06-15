import 'dart:async';
import 'package:flutter/material.dart';

enum TimerMode { study, breakTime, finished }

class TimerProvider extends ChangeNotifier {
  Timer? _timer;

  int studyMinutes = 25;
  int breakMinutes = 5;

  int remainingSeconds = 25 * 60;
  bool isRunning = false;
  TimerMode mode = TimerMode.study;

  void setStudyMinutes(int minutes) {
    studyMinutes = minutes;
    remainingSeconds = minutes * 60;
    mode = TimerMode.study;
    notifyListeners();
  }

  void setBreakMinutes(int minutes) {
    breakMinutes = minutes;
    notifyListeners();
  }

  void startTimer({
    VoidCallback? onStudyFinished,
    VoidCallback? onBreakFinished,
  }) {
    if (isRunning) return;

    isRunning = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
      } else {
        if (mode == TimerMode.study) {
          mode = TimerMode.breakTime;
          remainingSeconds = breakMinutes * 60;
          onStudyFinished?.call();
        } else {
          mode = TimerMode.finished;
          isRunning = false;
          timer.cancel();
          onBreakFinished?.call();
        }
      }

      notifyListeners();
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    isRunning = false;
    mode = TimerMode.study;
    remainingSeconds = studyMinutes * 60;
    notifyListeners();
  }

  void endTimer() {
    _timer?.cancel();
    isRunning = false;
    mode = TimerMode.finished;
    notifyListeners();
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get modeText {
    if (mode == TimerMode.study) return 'Focus Time';
    if (mode == TimerMode.breakTime) return 'Break Time';
    return 'Session Finished';
  }
}