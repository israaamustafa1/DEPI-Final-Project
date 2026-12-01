
import 'package:shared_preferences/shared_preferences.dart';

class TimerStorage {
  static String _remainingKey(String questId) =>
      'quest_timer_remaining_$questId';

  static String _statusKey(String questId) =>
      'quest_timer_status_$questId';

  static Future<void> save({
    required String questId,
    required int remainingSeconds,
    required String status,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _remainingKey(questId),
      remainingSeconds,
    );

    // التايمر لا يستأنف تلقائيًا بعد إعادة فتح التطبيق.
    await prefs.setString(
      _statusKey(questId),
      status == 'running' ? 'paused' : status,
    );
  }

  static Future<int?> getRemainingSeconds(String questId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_remainingKey(questId));
  }

  static Future<String?> getStatus(String questId) async {
    final prefs = await SharedPreferences.getInstance();
    final status = prefs.getString(_statusKey(questId));

    return status == 'running' ? 'paused' : status;
  }

  static Future<void> clear(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_remainingKey(questId));
    await prefs.remove(_statusKey(questId));
  }
}
