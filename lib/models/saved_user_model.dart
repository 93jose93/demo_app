import 'package:hive/hive.dart';
import 'user_model.dart';

@HiveType(typeId: 0)
class SavedUser extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String customName;

  @HiveField(2)
  final Map<String, dynamic> userJson;

  @HiveField(3)
  final String createdAt;

  SavedUser({
    required this.id,
    required this.customName,
    required this.userJson,
    required this.createdAt,
  });

  User get user => User.fromJson(Map<String, dynamic>.from(userJson));

  factory SavedUser.fromUser(User user, String customName) {
    return SavedUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customName: customName,
      userJson: user.toJson(),
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customName': customName,
      'user': userJson,
      'createdAt': createdAt,
    };
  }

  factory SavedUser.fromJson(Map<String, dynamic> json) {
    return SavedUser(
      id: json['id'] as String,
      customName: json['customName'] as String,
      userJson: json['user'] as Map<String, dynamic>,
      createdAt: json['createdAt'] as String,
    );
  }
}

