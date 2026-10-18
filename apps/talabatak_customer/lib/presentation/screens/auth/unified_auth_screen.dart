import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/widgets/talabatk_logo.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';
import 'package:talabatak_customer/presentation/widgets/cards/glass_card.dart';

/// Unified email/password entry — one screen for every role (Unified App).
///
/// After a successful sign-in:
///  • New accounts land on [ProfileCompletionScreen] (guard-driven).
///  • Returning users are routed by [RouteGuard] after the splash-time
///    [RoleResolver] result is re-evaluated on the next router refresh.
///
/// Https phone/Google flows remain available on their existing routes
/// (/auth/phone, Google button) — this screen only owns email credentials.
class UnifiedAuthScreen extends StatefulWidget {
  const UnifiedAuthScreen({super.key});

  @override
  State<UnifiedAuthScreen> createState() => _UnifiedAuthScreenState();
}

class _UnifiedAuthScreenState extends State<UnifiedAuthScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  late final AnimationController _entryController;
  late final Animation<double> _cardFade;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0, 1, curve: Curves.easeOutCubic),
      ),
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isRegisterMode) {
      await auth.registerWithEmail(
        email: _email.text.trim(),
        password: _password.text,
      );
    } else {
      await auth.signInWithEmail(
        email: _email.text.trim(),
        password: _password.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Never block navigation — RouteGuard transitions on success.
    if (auth.state is AuthError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final failure = (auth.state as AuthError).failure;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(failure.message, style: AppTypography.bodyMedium),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ));
        auth.clearError();
      });
    }

    final isLoading = auth.state is AuthLoading;

    return Scaffold(
      body: Stack(
        children: [
          // Ambient glow (mirrors splash)
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.electricBlue.withValues(alpha: 0.10),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -60,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.orangeAccent.withValues(alpha: 0.08),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _cardFade,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        const TalabatkLogo(fontSize: 40),
                        const SizedBox(height: 8),
                        Text(
                          _isRegisterMode
                              ? 'أنشئ حسابك في ثوانٍ'
                              : 'أهلاً بعودتك 👋',
                          style: AppTypography.titleMedium,
                        ),
                        const SizedBox(height: 24),
                        GlassCard(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ── Mode switch ──────────────────────
                                Row(
                                  children: [
                                    Expanded(
                                      child: _ModeTab(
                                        label: 'تسجيل الدخول',
                                        selected: !_isRegisterMode,
                                        onTap: () =>
                                            setState(() => _isRegisterMode = false),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _ModeTab(
                                        label: 'إنشاء حساب',
                                        selected: _isRegisterMode,
                                        onTap: () =>
                                            setState(() => _isRegisterMode = true),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  textDirection: TextDirection.ltr,
                                  decoration: const InputDecoration(
                                    labelText: 'البريد الإلكتروني',
                                    prefixIcon: Icon(Icons.alternate_email),
                                  ),
                                  validator: (v) {
                                    final value = v?.trim() ?? '';
                                    if (value.isEmpty) {
                                      return 'أدخل بريدك الإلكتروني';
                                    }
                                    if (!value.contains('@') ||
                                        !value.contains('.')) {
                                      return 'صيغة البريد غير صحيحة';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _password,
                                  obscureText: _obscurePassword,
                                  textDirection: TextDirection.ltr,
                                  decoration: InputDecoration(
                                    labelText: 'كلمة المرور',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined),
                                      onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword),
                                    ),
                                  ),
                                  validator: (v) {
                                    final value = v ?? '';
                                    if (value.isEmpty) {
                                      return 'أدخل كلمة المرور';
                                    }
                                    if (_isRegisterMode && value.length < 6) {
                                      return 'كلمة المرور 6 أحرف على الأقل';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) => _submit(auth),
                                ),
                                if (!_isRegisterMode) ...[
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton(
                                      onPressed: () => context
                                          .go('/auth/forgot-password'),
                                      child: const Text('نسيت كلمة المرور؟'),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                AppButton(
                                  label: _isRegisterMode
                                      ? 'إنشاء الحساب'
                                      : 'تسجيل الدخول',
                                  onPressed: () => _submit(auth),
                                  isLoading: isLoading,
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () => context.go('/auth/phone'),
                                  child: Text(
                                    'الدخول برقم الهاتف بدلاً من البريد',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: selected
            ? AppColors.electricBlue.withValues(alpha: 0.18)
            : Colors.transparent,
        border: Border.all(
          color: selected
              ? AppColors.electricBlue
              : AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: AppTypography.buttonMedium.copyWith(
                color: selected ? AppColors.electricBlue : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
