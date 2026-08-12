import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glow_container.dart';
import '../../../../core/widgets/primary_button.dart';
import 'otp_verification_screen.dart';

// Import our backend layers
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

class EmailInputScreen extends StatefulWidget {
  const EmailInputScreen({super.key});

  @override
  State<EmailInputScreen> createState() => _EmailInputScreenState();
}

class _EmailInputScreenState extends State<EmailInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isFocused = false;
  bool _isLoading = false; // Added loading state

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
    _emailController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final String email = _emailController.text.trim();

        // Call the Node.js Backend API for Email
        await _authRepository.requestOtp(email, 'email');

        // If successful, navigate to the OTP screen
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                isEmail: true,
                contactInfo: email,
              ),
            ),
          );
        }
      } catch (e) {
        // Show API errors to the user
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

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email address is required';
    }
    // Basic email validation regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppTheme.textOnSurfaceVariant,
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
                const Text("Enter your email", style: AppTheme.display),
                const SizedBox(height: 8),
                const Text(
                  "We'll send you a verification code.",
                  style: AppTheme.bodyLg,
                ),
                const SizedBox(height: 48),

                // Input Label
                Padding(
                  padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                  child: Text("EMAIL ADDRESS", style: AppTheme.labelCaps),
                ),

                // Input Field inside GlowContainer
                GlowContainer(
                  isGlowActive: _isFocused,
                  glowColor: AppTheme.primary,
                  backgroundColor: AppTheme.surfacePrimary,
                  border: Border.all(
                    color: _isFocused ? AppTheme.primary : AppTheme.border,
                  ),
                  borderRadius: 8,
                  child: TextFormField(
                    controller: _emailController,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    style: AppTheme.bodyLg.copyWith(color: AppTheme.textOnSurface),
                    cursorColor: AppTheme.primary,
                    decoration: InputDecoration(
                      hintText: "name@example.com",
                      hintStyle: AppTheme.bodyLg.copyWith(color: AppTheme.textOnSurfaceVariant.withOpacity(0.5)),
                      prefixIcon: const Icon(Icons.mail, color: AppTheme.textOnSurfaceVariant),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
                      errorStyle: const TextStyle(color: AppTheme.destructive),
                    ),
                    validator: _validateEmail,
                  ),
                ),

                const Spacer(),

                // Conditionally show loader or button
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : PrimaryButton(
                  label: "Send OTP",
                  suffixIcon: Icons.arrow_forward,
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),

                // Footer
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Privacy Policy", style: AppTheme.labelCaps),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text("•", style: AppTheme.labelCaps),
                    ),
                    Text("Terms of Service", style: AppTheme.labelCaps),
                  ],
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text("© 2026 SafeRoute", style: AppTheme.labelCaps),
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