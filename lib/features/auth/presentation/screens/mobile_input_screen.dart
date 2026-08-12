import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glow_container.dart';
import '../../../../core/widgets/primary_button.dart';
import 'otp_verification_screen.dart';

// Import our new backend layers
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

class MobileInputScreen extends StatefulWidget {
  const MobileInputScreen({super.key});

  @override
  State<MobileInputScreen> createState() => _MobileInputScreenState();
}

class _MobileInputScreenState extends State<MobileInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isFocused = false;
  bool _isLoading = false; // Added loading state
  final String _countryCode = "+91";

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

    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        // Strip spaces from the UI input to create clean E.164 format
        final String rawNumber = _mobileController.text.replaceAll(' ', '');
        final String fullNumber = "$_countryCode$rawNumber";

        // Call our Node.js Backend API
        await _authRepository.requestOtp(fullNumber, 'phone');

        // If successful, navigate to the next screen
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                isEmail: false,
                contactInfo: fullNumber, // Pass clean number to next screen
              ),
            ),
          );
        }
      } catch (e) {
        // Show API errors (like rate limiting) to the user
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

  String? _validateMobile(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }
    if (value.replaceAll(' ', '').length < 10) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppTheme.primary,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("SafeRoute", style: AppTheme.headlineLgMobile),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                const Text("Enter mobile number", style: AppTheme.display),
                const SizedBox(height: 8),
                const Text(
                  "We'll send you a verification code",
                  style: AppTheme.bodyLg,
                ),
                const SizedBox(height: 48),

                Padding(
                  padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                  child: Text(
                    "MOBILE NUMBER",
                    style: AppTheme.labelCaps.copyWith(letterSpacing: 1.5),
                  ),
                ),

                GlowContainer(
                  isGlowActive: _isFocused,
                  glowColor: AppTheme.primary,
                  backgroundColor: AppTheme.surfaceSecondary,
                  border: Border.all(
                    color: _isFocused ? AppTheme.primary.withOpacity(0.5) : AppTheme.border,
                  ),
                  borderRadius: 8,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                          child: Row(
                            children: [
                              Text(_countryCode, style: AppTheme.titleMd),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: AppTheme.textOnSurfaceVariant,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 56,
                        color: AppTheme.border,
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: _mobileController,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          style: AppTheme.titleMd.copyWith(color: AppTheme.textOnSurface),
                          cursorColor: AppTheme.primary,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _MobileNumberFormatter(),
                          ],
                          decoration: InputDecoration(
                            hintText: "000 000 0000",
                            hintStyle: AppTheme.titleMd.copyWith(
                              color: AppTheme.textOnSurfaceVariant.withOpacity(0.4),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                            errorStyle: const TextStyle(color: Colors.redAccent),
                          ),
                          validator: _validateMobile,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Conditionally show loader or button
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : PrimaryButton(
                  label: "Send OTP",
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Privacy Policy", style: AppTheme.labelCaps),
                    SizedBox(width: 24),
                    Text("Terms of Service", style: AppTheme.labelCaps),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    "© 2026 SafeRoute",
                    style: AppTheme.labelCaps.copyWith(color: AppTheme.textOnSurfaceVariant.withOpacity(0.5)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if ((i == 2 || i == 5) && i != text.length - 1) {
        buffer.write(' ');
      }
    }
    final string = buffer.toString();
    if (string.length > 12) return oldValue;
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}