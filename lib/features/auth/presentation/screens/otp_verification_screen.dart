import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/otp_input_grid.dart';
import '../../../../core/widgets/primary_button.dart';
import 'success_screen.dart';

// Import our new backend layers
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

class OtpVerificationScreen extends StatefulWidget {
  final bool isEmail;
  final String contactInfo;

  const OtpVerificationScreen({
    super.key,
    required this.isEmail,
    required this.contactInfo,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  int _timeLeft = 30;
  Timer? _timer;
  String _currentOtp = "";
  bool _isLoading = false;

  // Initialize Backend Repository
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();

    // Dependency Initialization
    final secureStorage = SecureStorageService();
    final apiClient = ApiClient(secureStorage);
    final remoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    _authRepository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      secureStorage: secureStorage,
    );

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _timeLeft = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _verifyCode() async {
    if (_currentOtp.length == 6) {
      setState(() => _isLoading = true);

      try {
        final type = widget.isEmail ? 'email' : 'phone';

        // Call the Node.js API to verify OTP
        await _authRepository.verifyOtp(widget.contactInfo, type, _currentOtp);

        // If success, user is saved to DB and token is stored in SecureStorage!
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SuccessScreen()),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('ApiException: ', '')),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _resendCode() async {
    if (_timeLeft > 0) return;

    setState(() => _isLoading = true);
    try {
      final type = widget.isEmail ? 'email' : 'phone';
      await _authRepository.requestOtp(widget.contactInfo, type);

      _startTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP Resent successfully!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('ApiException: ', '')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedTime = _timeLeft < 10 ? "00:0$_timeLeft" : "00:$_timeLeft";

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          splashRadius: 24,
        ),
        title: Text("SafeGuard", style: AppTheme.titleMd.copyWith(color: AppTheme.primary)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(
                widget.isEmail ? "Verify your email" : "Verify your mobile",
                style: AppTheme.headlineLgMobile,
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: AppTheme.bodyLg,
                  children: [
                    const TextSpan(text: "We've sent a 6-digit verification code to\n"),
                    TextSpan(
                      text: widget.contactInfo,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textOnSurface),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              OtpInputGrid(
                length: 6,
                onCompleted: (otp) {
                  setState(() => _currentOtp = otp);
                },
              ),

              const Spacer(),

              // Conditionally show loader or verify button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : PrimaryButton(
                label: "Verify code",
                onPressed: _currentOtp.length == 6 ? _verifyCode : () {},
              ),
              const SizedBox(height: 24),

              Center(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Didn't receive the code? ", style: AppTheme.bodyMd),
                        GestureDetector(
                          onTap: _resendCode,
                          child: Text(
                            _timeLeft > 0 ? "Resend code in $formattedTime" : "Resend code",
                            style: AppTheme.bodyMd.copyWith(
                              color: _timeLeft == 0 ? AppTheme.primary : AppTheme.textOnSurfaceVariant.withOpacity(0.5),
                              fontWeight: _timeLeft == 0 ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        widget.isEmail ? "Use a different email" : "Use a different mobile number",
                        style: AppTheme.bodyMd.copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: AppTheme.border,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}