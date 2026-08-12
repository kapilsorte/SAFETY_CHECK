import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<void> requestOtp(String identifier, String type);
  Future<Map<String, dynamic>> verifyOtp(String identifier, String type, String otp);
  Future<Map<String, dynamic>> googleAuth(String idToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<void> requestOtp(String identifier, String type) async {
    try {
      await apiClient.dio.post(
        ApiEndpoints.requestOtp,
        data: {
          'identifier': identifier,
          'type': type,
        },
      );
    } on DioException catch (e) {
      throw e.error ?? Exception('Failed to request OTP');
    }
  }

  @override
  Future<Map<String, dynamic>> googleAuth(String idToken) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.googleAuth,
        data: {
          'idToken': idToken,
          'deviceId': 'flutter_client_device',
        },
      );
      return response.data['data'];
    } on DioException catch (e) {
      throw e.error ?? Exception('Failed to authenticate with Google');
    }
  }

  @override
  Future<Map<String, dynamic>> verifyOtp(String identifier, String type, String otp) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          'identifier': identifier,
          'type': type,
          'otp': otp,
          'deviceId': 'flutter_client_device', // Ideally generated dynamically
        },
      );

      // The backend returns { success: true, data: { user: {...}, accessToken: "...", refreshToken: "..." } }
      return response.data['data'];
    } on DioException catch (e) {
      throw e.error ?? Exception('Failed to verify OTP');
    }
  }
}