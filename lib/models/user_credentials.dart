import 'package:hive/hive.dart';

part 'user_credentials.g.dart';

@HiveType(typeId: 4)
class UserCredentials extends HiveObject {
  @HiveField(0)
  String email;

  @HiveField(1)
  String passwordHash; // Store hashed password (in production, use proper hashing)

  @HiveField(2)
  String userId;

  @HiveField(3)
  DateTime createdAt;

  UserCredentials({
    required this.email,
    required this.passwordHash,
    required this.userId,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'passwordHash': passwordHash,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserCredentials.fromJson(Map<String, dynamic> json) {
    return UserCredentials(
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      userId: json['userId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
