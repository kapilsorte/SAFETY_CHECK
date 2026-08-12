import '../entities/user.dart';

abstract class AuthRepository {
  Future<void> requestOtp(String identifier, String type);
  Future<User> verifyOtp(String identifier, String type, String otp);
  Future<User> googleAuth(String idToken);
  Future<void> logout();
}

