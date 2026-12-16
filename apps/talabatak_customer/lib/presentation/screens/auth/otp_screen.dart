import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// OTP verification screen — Step 2 of phone authentication.
///
/// ─── State-Driven Architecture ────────────────────────────────────────
/// This screen reads [verificationId] and [phoneNumber] directly from
/// [AuthProvider.state] (which must be [AuthOtpSent]).
/// It does NOT accept these as constructor parameters.
///
/// The route guard ensures this screen is only reachable when the
/// auth state IS [AuthOtpSent]. If state changes (e.g. OTP verified
/// → [AuthAuthenticated]), GoRouter handles navigation automatically.
///
/// ─── Unsafe Cast Elimination ──────────────────────────────────────────
/// All state reads use pattern matching (is/switch), never 'as' casts.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with TickerProviderStateMixin {
  static const int _otpLength = AppConstants.otpLength;
  static const int _resendSeconds = 60;

  final List<TextEditingController> _controllers =
      List.generate(_otpLength, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(_otpLength, (_) => FocusNode());

  late int _secondsLeft;
  Timer? _timer;
  bool _canResend = false;

  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _secondsLeft = _resendSeconds;
    _startTimer();

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeIn));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();

    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNodes.first.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    _entryCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
        if (mounted) setState(() => _canResend = true);
      } else {
        if (mounted) setState(() => _secondsLeft--);
      }
    });
  }

  String get _fullOtp => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    if (value.isEmpty) {
      if (index > 0) _focusNodes[index - 1].requestFocus();
      return;
    }
    if (index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
      if (_fullOtp.length == _otpLength) _submitOtp();
    }
  }

  Future<void> _submitOtp() async {
    final otp = _fullOtp;
    if (otp.length != _otpLength) return;

    final auth = context.read<AuthProvider>();

    // Read verificationId safely from current state
    final currentState = auth.state;
    if (currentState is! AuthOtpSent) return;

    await auth.confirmOtp(
      verificationId: currentState.verificationId,
      otp: otp,
    );

    if (!mounted) return;

    // Safe pattern-match — no unsafe cast
    final newState = auth.state;
    if (newState is AuthError) {
      _showError(newState.message);
      auth.clearError();
      _clearFields();
    }
    // AuthAuthenticated → GoRouter handles navigation automatically
  }

  void _clearFields() {
    for (final c in _controllers) {
      c.clear();
    }
    if (_focusNodes.isNotEmpty) _focusNodes.first.requestFocus();
  }

  Future<void> _resendOtp(String phoneNumber) async {
    if (!_canResend) return;
    setState(() {
      _canResend = false;
      _secondsLeft = _resendSeconds;
    });
    _startTimer();

    final auth = context.read<AuthProvider>();
    await auth.sendOtp(phoneNumber);

    if (!mounted) return;

    // Safe pattern-match
    final newState = auth.state;
    if (newState is AuthError) {
      _showError(newState.message);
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
          onPressed: () {
            context.read<AuthProvider>().cancelOtpFlow();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // ── Read phone/verificationId from state — no extras ────
          final currentState = auth.state;

          // Guard: this screen is only valid when AuthOtpSent
          if (currentState is! AuthOtpSent) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.electricBlue),
            );
          }

          return SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    Text('رمز التحقق', style: AppTypography.displaySmall),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.textSecondary),
                        children: [
                          const TextSpan(text: 'أدخل الرمز المرسل إلى '),
                          TextSpan(
                            text: currentState.phoneNumber,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.electricBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),

                    _buildOtpFields(auth),

                    const SizedBox(height: 32),

                    _buildResendRow(currentState.phoneNumber),

                    const Spacer(),

                    AppButton(
                      label: 'تحقق',
                      isLoading: auth.isLoading,
                      enabled: _fullOtp.length == _otpLength && !auth.isLoading,
                      onPressed: auth.isLoading ? null : _submitOtp,
                    ),

                    SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOtpFields(AuthProvider auth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_otpLength, (index) {
        return SizedBox(
          width: 48,
          height: 60,
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            enabled: !auth.isLoading,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.electricBlue,
              letterSpacing: 0,
            ),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: AppColors.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.electricBlue, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.error),
              ),
            ),
            onChanged: (v) => _onDigitChanged(index, v),
            onEditingComplete: () {
              if (index < _otpLength - 1) {
                _focusNodes[index + 1].requestFocus();
              }
            },
          ),
        );
      }),
    );
  }

  Widget _buildResendRow(String phoneNumber) {
    return Center(
      child: _canResend
          ? GestureDetector(
              onTap: () => _resendOtp(phoneNumber),
              child: Text(
                'إعادة إرسال الرمز',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.electricBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
            )
          : RichText(
              text: TextSpan(
                style: AppTypography.bodySmall,
                children: [
                  const TextSpan(text: 'إعادة الإرسال خلال '),
                  TextSpan(
                    text: '$_secondsLeft ث',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.electricBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
