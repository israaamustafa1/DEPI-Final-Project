import 'package:cloud_firestore/cloud_firestore.dart';

enum ChallengeStatus { active, completed }

class Challenge {
  final String challengeId;
  final String creatorId;
  final String opponentId;
  final int creatorXP;
  final int opponentXP;
  final DateTime startDate;
  final DateTime endDate;
  final ChallengeStatus status;

  final String? winnerId;

  final List<String> appliedEventIds;

  static const String tieMarker = 'tie';

  static const Duration duration = Duration(days: 3);

  const Challenge({
    required this.challengeId,
    required this.creatorId,
    required this.opponentId,
    required this.creatorXP,
    required this.opponentXP,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.winnerId,
    this.appliedEventIds = const [],
  });

  bool get isActive => status == ChallengeStatus.active;
  bool get isCompleted => status == ChallengeStatus.completed;
  bool get isTie => isCompleted && winnerId == tieMarker;

  bool isExpired(DateTime now) => !now.isBefore(endDate);

  bool isWithinWindow(DateTime earnedAt) =>
      !earnedAt.isBefore(startDate) && earnedAt.isBefore(endDate);

  bool involvesUser(String uid) => uid == creatorId || uid == opponentId;

  int xpFor(String uid) => uid == creatorId ? creatorXP : opponentXP;
  int xpAgainst(String uid) => uid == creatorId ? opponentXP : creatorXP;

  String opponentOf(String uid) => uid == creatorId ? opponentId : creatorId;

  static String docIdFor(String uidA, String uidB) {
    final pair = [uidA, uidB]..sort();
    return '${pair[0]}__${pair[1]}';
  }

  factory Challenge.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Challenge(
      challengeId: d['challengeId'] as String? ?? doc.id,
      creatorId: d['creatorId'] as String,
      opponentId: d['opponentId'] as String,
      creatorXP: (d['creatorXP'] as num? ?? 0).toInt(),
      opponentXP: (d['opponentXP'] as num? ?? 0).toInt(),
      startDate: (d['startDate'] as Timestamp).toDate(),
      endDate: (d['endDate'] as Timestamp).toDate(),
      status: (d['status'] as String? ?? 'active') == 'completed'
          ? ChallengeStatus.completed
          : ChallengeStatus.active,
      winnerId: d['winnerId'] as String?,
      appliedEventIds:
          (d['appliedEventIds'] as List?)?.cast<String>() ?? const [],
    );
  }

  Map<String, dynamic> toMap() => {
        'challengeId': challengeId,
        'creatorId': creatorId,
        'opponentId': opponentId,
        'creatorXP': creatorXP,
        'opponentXP': opponentXP,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'status': status.name,
        'winnerId': winnerId,
        'appliedEventIds': appliedEventIds,
      };
}
