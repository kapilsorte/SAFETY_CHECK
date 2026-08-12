import '../../domain/entities/user.dart';

class UserModel extends User {
  UserModel({
    required super.id,
    super.email,
    super.phoneNumber,
    required super.emailVerified,
    required super.phoneVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      emailVerified: json['emailVerified'] ?? false,
      phoneVerified: json['phoneVerified'] ?? false,
    );
  }
}