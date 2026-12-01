import 'package:depi_final_project/features/quests/data/model/quest_model.dart';
import 'package:intl/intl.dart';

class QuestFormatters {
  static String dueLabel(QuestModel q) {
    if (q.isCompleted && q.completedAt != null) {
      return 'Completed ${DateFormat('h:mm a').format(q.completedAt!)}';
    }
    final d = q.dueDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
    final time = DateFormat('h:mm a').format(d);

    if (d.isBefore(now)) return 'Overdue · ${DateFormat('MMM d').format(d)}';
    if (diff == 0) return 'Due Today · $time';
    if (diff == 1) return 'Due Tomorrow';
    return 'Due ${DateFormat('MMM d').format(d)} · $time';
  }

  static String dueDetails(DateTime d) =>
      DateFormat('MMM d, h:mm a').format(d);
}
