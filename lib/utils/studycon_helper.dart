class StudyconHelper {
  static String getDefaultIcon(int totalMinutes) {
    if (totalMinutes >= 1200) return '👑';
    if (totalMinutes >= 600) return '🧠';
    if (totalMinutes >= 300) return '🔥';
    if (totalMinutes >= 60) return '📖';
    return '🌱';
  }

  static String getDefaultLevelName(int totalMinutes) {
    if (totalMinutes >= 1200) return 'Master Student';
    if (totalMinutes >= 600) return 'Study Warrior';
    if (totalMinutes >= 300) return 'Deep Learner';
    if (totalMinutes >= 60) return 'Focus Starter';
    return 'Beginner Learner';
  }
}