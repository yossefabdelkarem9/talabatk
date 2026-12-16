import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';
import 'package:talabatak_customer/presentation/widgets/cards/glass_card.dart';
import 'package:talabatak_customer/presentation/widgets/common/app_logo.dart';

/// Login screen — phone or Google authentication entry point.
///
/// Error display is handled by a single [Consumer] listener.
/// No unsafe casts — all state reads use pattern matching.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));
    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeIn),
      ),
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.bodyMedium),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // ── Safe pattern-match error display ─────────────────────
          // No unsafe cast — 'is AuthError' check first, then access .message
          final currentState = auth.state;
          if (currentState is AuthError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _showErrorSnackBar(currentState.message);
              auth.clearError();
            });
          }

          return Stack(
            children: [
              _buildBackground(),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 48),

                      FadeTransition(
                        opacity: _logoFade,
                        child: const AppLogo(
                          size: 88,
                          showTagline: true,
                          animate: true,
                        ),
                      ),

                      const SizedBox(height: 48),

                      SlideTransition(
                        position: _cardSlide,
                        child: FadeTransition(
                          opacity: _cardFade,
                          child: GlassCard(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'تسجيل الدخول',
                                  style: AppTypography.headlineMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'اختر طريقة تسجيل الدخول المفضلة لديك',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 32),

                                AppButton(
                                  label: 'الدخول برقم الهاتف',
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => context
                                          .push(RouteConstants.phoneInput),
                                  isLoading: false,
                                  variant: AppButtonVariant.outline,
                                  icon: const Icon(
                                    Icons.phone_rounded,
                                    color: AppColors.electricBlue,
                                    size: 20,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                AppButton(
                                  label: 'الدخول بالبريد الإلكتروني',
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => context
                                          .push(RouteConstants.emailLogin),
                                  isLoading: false,
                                  icon: const Icon(
                                    Icons.email_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Row(
                                  children: [
                                    const Expanded(
                                        child: Divider(
                                            color: AppColors.border,
                                            height: 1)),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Text('أو',
                                          style: AppTypography.labelSmall),
                                    ),
                                    const Expanded(
                                        child: Divider(
                                            color: AppColors.border,
                                            height: 1)),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                _GoogleSignInButton(
                                  isLoading: auth.isLoading,
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => auth.signInWithGoogle(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      FadeTransition(
                        opacity: _cardFade,
                        child: _buildTermsText(),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
        ),
        Positioned(
          top: -80,
          right: -80,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.electricBlue.withValues(alpha: 0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.orangeAccent.withValues(alpha: 0.07),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppTypography.caption,
        children: [
          const TextSpan(text: 'بالمتابعة، أنت توافق على '),
          TextSpan(
            text: 'شروط الاستخدام',
            style: AppTypography.caption.copyWith(
              color: AppColors.electricBlue,
              decoration: TextDecoration.underline,
            ),
          ),
          const TextSpan(text: ' و'),
          TextSpan(
            text: 'سياسة الخصوصية',
            style: AppTypography.caption.copyWith(
              color: AppColors.electricBlue,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Google Sign-In Button ─────────────────────────────────────────────

class _GoogleSignInButton extends StatefulWidget {
  const _GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  State<_GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<_GoogleSignInButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      value: 1.0,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) =>
          Transform.scale(scale: _scaleAnim.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _scaleCtrl.forward(),
        onTapUp: (_) {
          _scaleCtrl.reverse();
          widget.onPressed?.call();
        },
        onTapCancel: () => _scaleCtrl.reverse(),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: widget.isLoading
              ? const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.electricBlue,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.borderLight, width: 1.5),
                      ),
                      child: const Center(
                        child: Text(
                          'G',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'الدخول بحساب Google',
                      style: AppTypography.buttonMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
