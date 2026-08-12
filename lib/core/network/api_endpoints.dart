class ApiEndpoints {
  // 🚨 CHOOSE THE CORRECT URL FOR YOUR DEVICE:

  // 1. If using an iOS Simulator:
  // static const String baseUrl = 'http://127.0.0.1:5000/api/v1';

  // 2. If using an Android Emulator (ACTIVE):
  static const String baseUrl = 'http://10.0.2.2:5000/api/v1';

  // 3. If using a PHYSICAL iPhone or Android device plugged into your Mac:
  // static const String baseUrl = 'http://192.168.1.X:5000/api/v1';

  static const String requestOtp = '/auth/request-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refresh = '/auth/refresh';
  static const String googleAuth = '/auth/google';
}