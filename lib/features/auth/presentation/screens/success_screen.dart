import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/primary_button.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const Spacer(),

              // Pulsing Icon
              Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_pulseController, _ringController]),
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Expanding Ring (Ping)
                        Transform.scale(
                          scale: 1.0 + (_ringController.value * 0.5),
                          child: Opacity(
                            opacity: 1.0 - _ringController.value,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.primary.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Pulsing Base
                        Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceSecondary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.border),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.1 + (_pulseController.value * 0.1)),
                                blurRadius: 30 + (_pulseController.value * 20),
                                spreadRadius: 5 + (_pulseController.value * 5),
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.verified_user,
                            size: 64,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 48),

              Text("You're all set", style: AppTheme.display),
              const SizedBox(height: 16),
              Text(
                "Welcome back. Your account has been securely verified.",
                style: AppTheme.bodyLg,
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              PrimaryButton(
                label: "Continue",
                onPressed: () {
                  // Navigate to home/dashboard
                },
              ),
              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, size: 16, color: AppTheme.textOnSurfaceVariant),
                  const SizedBox(width: 8),
                  Text(
                    "Your account is protected with secure authentication.",
                    style: AppTheme.labelCaps,
                  ),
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