import 'package:shared_preferences/shared_preferences.dart';

class AiQuotaService {
  static const int _dailyLimit = 5;
  static const String _countKey = 'ai_usage_count';
  static const String _dateKey = 'ai_usage_date';

  Future<int> getRemainingQuota() async {
    final prefs = await SharedPreferences.getInstance();
    _resetIfNewDay(prefs);
    final used = prefs.getInt(_countKey) ?? 0;
    return (_dailyLimit - used).clamp(0, _dailyLimit);
  }

  Future<bool> canUseAI() async {
    final remaining = await getRemainingQuota();
    return remaining > 0;
  }

  Future<void> incrementUsage() async {
    final prefs = await SharedPreferences.getInstance();
    _resetIfNewDay(prefs);
    final used = prefs.getInt(_countKey) ?? 0;
    await prefs.setInt(_countKey, used + 1);
  }

  void _resetIfNewDay(SharedPreferences prefs) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_dateKey) ?? '';
    if (savedDate != today) {
      prefs.setInt(_countKey, 0);
      prefs.setString(_dateKey, today);
    }
  }
}