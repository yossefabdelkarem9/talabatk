import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/utils/validators.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// Phone number input — Step 1 of phone authentication.
///
/// After [AuthProvider.sendOtp] succeeds, the state transitions to
/// [AuthOtpSent]. The [AuthRouterBridge] fires a GoRouter refresh, and
/// the route guard redirects automatically to [RouteConstants.otp].
///
/// ─── Navigation Responsibility ────────────────────────────────────────
/// This screen does NOT navigate imperatively. GoRouter is the single
/// source of truth. No [context.push] calls exist here.
class PhoneInputScreen extends StatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  State<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends State<PhoneInputScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _phoneFocus = FocusNode();

  late final AnimationController _entryCtrl;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeIn));
    _entryCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _phoneFocus.requestFocus(),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocus.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  String _buildE164Phone() {
    final raw = _phoneController.text.trim().replaceAll(' ', '');
    if (raw.startsWith('0')) return '+20${raw.substring(1)}';
    if (raw.startsWith('20')) return '+$raw';
    return '+20$raw';
  }

  Future<void> _onContinue(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final phoneE164 = _buildE164Phone();

    // ── Pure state-driven flow ─────────────────────────────────────
    // sendOtp transitions state to AuthOtpSent on success.
    // AuthRouterBridge detects the change → GoRouter redirect fires.
    // RouteGuard sees AuthOtpSent → redirects to /auth/otp.
    // No imperative navigation here.
    await auth.sendOtp(phoneE164);

    // Error feedback only — navigation is handled by the router.
    if (!mounted) return;
    final currentState = auth.state;
    if (currentState is AuthError) {
      _showError(currentState.message);
      auth.clearError();
    }
  }

  void _showError(String message) {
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) => SlideTransition(
          position: _slideAnim,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Text('رقم هاتفك', style: AppTypography.displaySmall),
                    const SizedBox(height: 8),
                    Text(
                      'سنرسل لك رمز تحقق مكون من 6 أرقام',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 40),

                    // Phone field
                    TextFormField(
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      enabled: !auth.isLoading,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      maxLength: 11,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: AppTypography.headlineSmall.copyWith(
                        letterSpacing: 2,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                              color: AppColors.electricBlue, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: AppColors.error),
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🇪🇬', style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 8),
                              Text(
                                AppConstants.defaultCountryCode,
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.electricBlue,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                  width: 1, height: 20, color: AppColors.border),
                            ],
                          ),
                        ),
                        hintText: '01XXXXXXXXX',
                        hintStyle: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textHint,
                          letterSpacing: 2,
                        ),
                      ),
                      validator: AppValidators.phone,
                    ),

                    const SizedBox(height: 12),
                    Text(
                      'مثال: 01XXXXXXXXX',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textTertiary),
                    ),

                    const Spacer(),

                    AppButton(
                      label: 'إرسال الرمز',
                      isLoading: auth.isLoading,
                      onPressed:
                          auth.isLoading ? null : () => _onContinue(auth),
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                    ),

                    SizedBox(
                        height: MediaQuery.paddingOf(context).bottom + 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
