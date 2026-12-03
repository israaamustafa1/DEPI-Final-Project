
import 'package:shared_preferences/shared_preferences.dart';

class TimerStorage {
  static String _remainingKey(String questId) =>
      'quest_timer_remaining_$questId';

  static String _statusKey(String questId) =>
      'quest_timer_status_$questId';

  static String _endTimeKey(String questId) =>
      'quest_timer_end_time_$questId';

  static String _sessionSecondsKey(String questId) =>
      'quest_timer_session_seconds_$questId';

  static Future<void> save({
    required String questId,
    required int remainingSeconds,
    required String status,
    DateTime? endTime,
    int? sessionSeconds,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _remainingKey(questId),
      remainingSeconds,
    );

    await prefs.setString(
      _statusKey(questId),
      status,
    );

    if (endTime != null && status == 'running') {
      await prefs.setInt(
        _endTimeKey(questId),
        endTime.millisecondsSinceEpoch,
      );
    } else {
      await prefs.remove(_endTimeKey(questId));
    }

    if (sessionSeconds != null && sessionSeconds > 0) {
      await prefs.setInt(
        _sessionSecondsKey(questId),
        sessionSeconds,
      );
    }
  }

  static Future<int?> getRemainingSeconds(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_remainingKey(questId));
  }

  static Future<String?> getStatus(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_statusKey(questId));
  }

  static Future<DateTime?> getEndTime(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    final milliseconds = prefs.getInt(_endTimeKey(questId));

    if (milliseconds == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(milliseconds);
  }

  static Future<int?> getSessionSeconds(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_sessionSecondsKey(questId));
  }

  static Future<void> clear(String questId) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_remainingKey(questId));
    await prefs.remove(_statusKey(questId));
    await prefs.remove(_endTimeKey(questId));
    await prefs.remove(_sessionSecondsKey(questId));
  }
}
