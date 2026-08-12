import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glow_container.dart';
import 'email_input_screen.dart';
import 'mobile_input_screen.dart';
import 'success_screen.dart'; // Add this import

// Backend imports
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthMethodSelectionScreen extends StatefulWidget {
  const AuthMethodSelectionScreen({super.key});

  @override
  State<AuthMethodSelectionScreen> createState() => _AuthMethodSelectionScreenState();
}

class _AuthMethodSelectionScreenState extends State<AuthMethodSelectionScreen> {
  bool _isLoading = false;
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    // Initialize Backend Repository
    final secureStorage = SecureStorageService();
    final apiClient = ApiClient(secureStorage);
    final remoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    _authRepository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      secureStorage: secureStorage,
    );
  }

  void _navigateToInput(BuildContext context, bool isEmail) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => isEmail
            ? const EmailInputScreen()
            : const MobileInputScreen(),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    try {
      // 1. Trigger the native Google Sign-In flow
      // 🚨 FIX: Replace the placeholder string with your actual Web Client ID
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: '1234567890-abcdefghijklmnopqrstuvwxyz.apps.googleusercontent.com',
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // If user cancels the sign-in modal, stop here
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      // 2. Get the auth details (which contains the ID Token)
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken != null) {
        // 3. Send the ID Token to our Node.js Backend
        await _authRepository.googleAuth(idToken);

        // 4. Navigate to success if everything worked!
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SuccessScreen()),
          );
        }
      } else {
        throw Exception("Failed to retrieve Google ID Token");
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 60),
              // Header
              const Text("Welcome back", style: AppTheme.headlineLgMobile),
              const SizedBox(height: 8),
              const Text(
                "Choose how you'd like to sign in securely.",
                style: AppTheme.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Auth Options
              _MethodCard(
                icon: Icons.smartphone,
                title: "Continue with mobile",
                subtitle: "Receive a verification code by SMS",
                onTap: () => _navigateToInput(context, false),
              ),
              const SizedBox(height: 16),
              _MethodCard(
                icon: Icons.mail_rounded,
                title: "Continue with email",
                subtitle: "Receive a verification code by email",
                onTap: () => _navigateToInput(context, true),
              ),

              const SizedBox(height: 32),

              // Divider
              const Row(
                children: [
                  Expanded(child: Divider(color: AppTheme.border)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text("OR", style: AppTheme.labelCaps),
                  ),
                  Expanded(child: Divider(color: AppTheme.border)),
                ],
              ),

              const SizedBox(height: 32),

              // Google Auth Button or Loading Indicator
              _isLoading
                  ? const CircularProgressIndicator()
                  : InkWell(
                onTap: _handleGoogleSignIn,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.surfacePrimary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        child: SvgPicture.string(
                          '''<svg fill="none" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"/><path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"/><path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" fill="#FBBC05"/><path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"/></svg>''',
                          width: 20,
                          height: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text("Continue with Google", style: AppTheme.titleMd),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Footer
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock, size: 14, color: AppTheme.textOnSurfaceVariant),
                  SizedBox(width: 4),
                  Text(
                    "Your information is protected and securely encrypted.",
                    style: AppTheme.labelCaps,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Privacy Policy", style: AppTheme.labelCaps),
                  SizedBox(width: 24),
                  Text("Terms of Service", style: AppTheme.labelCaps),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_MethodCard> createState() => _MethodCardState();
}

class _MethodCardState extends State<_MethodCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isHovered = true),
      onTapUp: (_) {
        setState(() => _isHovered = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isHovered = false),
      child: GlowContainer(
        isGlowActive: _isHovered,
        glowColor: AppTheme.primary,
        backgroundColor: AppTheme.surfacePrimary,
        border: Border.all(color: AppTheme.border),
        borderRadius: 20,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSecondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.border),
                ),
                child: Icon(widget.icon, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: AppTheme.titleMd),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: AppTheme.bodyMd),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: _isHovered ? AppTheme.primary : AppTheme.textOnSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}