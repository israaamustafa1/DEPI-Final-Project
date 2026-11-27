
class UserModel {
  final String uid;
  final String fullName;
  final String username;
  final String email;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.username,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'username': username,
      'email': email,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'],
      fullName: json['fullName'],
      username: json['username'],
      email: json['email'],
    );
  }
}
