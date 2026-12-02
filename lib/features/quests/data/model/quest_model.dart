
import 'package:cloud_firestore/cloud_firestore.dart';

enum QuestDifficulty {
  easy(
    xp: 10,
    title: 'Easy',
    subtitle: 'Quick task or light daily habit',
  ),
  medium(
    xp: 20,
    title: 'Medium',
    subtitle: 'Focused session or solid milestone',
  ),
  hard(
    xp: 30,
    title: 'Hard',
    subtitle: 'Deep work or high-effort challenge',
  );

  const QuestDifficulty({
    required this.xp,
    required this.title,
    required this.subtitle,
  });

  final int xp;
  final String title;
  final String subtitle;
}

enum QuestStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  const QuestStatus(this.label);

  final String label;
}

class QuestModel {
  final String id;
  final String uid;
  final String title;
  final String description;
  final QuestDifficulty difficulty;
  final int xp;
  final int durationMinutes;
  final DateTime dueDate;
  final QuestStatus status;
  final DateTime? completedAt;
  final DateTime createdAt;

  // Timer persistence fields
  final int remainingSeconds;
  final String timerStatus;
  final DateTime? timerUpdatedAt;

  QuestModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.xp,
    this.durationMinutes = 25,
    required this.dueDate,
    required this.status,
    this.completedAt,
    required this.createdAt,
    int? remainingSeconds,
    this.timerStatus = 'idle',
    this.timerUpdatedAt,
  })  : remainingSeconds =
            remainingSeconds ?? durationMinutes * 60,
        assert(durationMinutes > 0),
        assert((remainingSeconds ?? durationMinutes * 60) >= 0);

 bool get isCompleted => status == QuestStatus.completed;

bool get isOverdue =>
    !isCompleted && DateTime.now().isAfter(dueDate);

  QuestModel copyWith({
    String? id,
    String? uid,
    String? title,
    String? description,
    QuestDifficulty? difficulty,
    int? xp,
    int? durationMinutes,
    DateTime? dueDate,
    QuestStatus? status,
    DateTime? completedAt,
    DateTime? createdAt,
    int? remainingSeconds,
    String? timerStatus,
    DateTime? timerUpdatedAt,
  }) {
    return QuestModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      xp: xp ?? this.xp,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      timerStatus: timerStatus ?? this.timerStatus,
      timerUpdatedAt: timerUpdatedAt ?? this.timerUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'title': title,
      'description': description,
      'difficulty': difficulty.name,
      'xp': xp,
      'durationMinutes': durationMinutes,
      'dueDate': Timestamp.fromDate(dueDate),
      'status': status.name,
      'completedAt': completedAt == null
          ? null
          : Timestamp.fromDate(completedAt!),
      'createdAt': Timestamp.fromDate(createdAt),

      // Timer persistence
      'remainingSeconds': remainingSeconds,
      'timerStatus': timerStatus,
      'timerUpdatedAt': timerUpdatedAt == null
          ? null
          : Timestamp.fromDate(timerUpdatedAt!),
    };
  }

  static DateTime _readDate(dynamic value, DateTime fallback) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    return fallback;
  }

  static int _readInt(dynamic value, int fallback) {
    if (value is num) return value.toInt();
    return fallback;
  }

  factory QuestModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();

    final rawDifficulty = json['difficulty'];
    final rawStatus = json['status'];

    final duration = _readInt(json['durationMinutes'], 25);

    return QuestModel(
      id: json['id']?.toString() ?? '',
      uid: json['uid']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      difficulty: QuestDifficulty.values.firstWhere(
        (d) => d.name == rawDifficulty,
        orElse: () => QuestDifficulty.medium,
      ),
      xp: _readInt(json['xp'], 20),
      durationMinutes: duration > 0 ? duration : 25,
      dueDate: _readDate(json['dueDate'], now),
      status: QuestStatus.values.firstWhere(
        (s) => s.name == rawStatus,
        orElse: () => QuestStatus.pending,
      ),
      completedAt: json['completedAt'] == null
          ? null
          : _readDate(json['completedAt'], now),
      createdAt: _readDate(json['createdAt'], now),

      // Old quests remain compatible.
      remainingSeconds: _readInt(
        json['remainingSeconds'],
        (duration > 0 ? duration : 25) * 60,
      ),
      timerStatus: json['timerStatus']?.toString() ?? 'idle',
      timerUpdatedAt: json['timerUpdatedAt'] == null
          ? null
          : _readDate(json['timerUpdatedAt'], now),
    );
  }
}
