import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<void> requestOtp(String identifier, String type) async {
    await remoteDataSource.requestOtp(identifier, type);
  }

  @override
  Future<User> googleAuth(String idToken) async {
    final responseData = await remoteDataSource.googleAuth(idToken);

    // Save tokens securely, exactly like OTP!
    await secureStorage.saveTokens(
      accessToken: responseData['accessToken'],
      refreshToken: responseData['refreshToken'],
    );

    return UserModel.fromJson(responseData['user']);
  }

  @override
  Future<User> verifyOtp(String identifier, String type, String otp) async {
    final responseData = await remoteDataSource.verifyOtp(identifier, type, otp);

    // Save tokens securely
    await secureStorage.saveTokens(
      accessToken: responseData['accessToken'],
      refreshToken: responseData['refreshToken'],
    );

    // Return the mapped User entity
    return UserModel.fromJson(responseData['user']);
  }

  @override
  Future<void> logout() async {
    await secureStorage.clearTokens();
    // Optional: Make a network call to the backend to revoke the session here
  }
}