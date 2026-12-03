
import 'package:depi_final_project/core/config/level_config.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String username;
  final String email;
  final int xp;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.username,
    required this.email,
    this.xp = 0,
  });

  // Calculate the user's level based on total XP.
  int get level => LevelConfig.calculateLevel(xp);

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'username': username,
      'email': email,
      'xp': xp,
      'level': level,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      xp: (json['xp'] as num?)?.toInt() ?? 0,
    );
  }
}
