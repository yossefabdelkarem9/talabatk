import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;
  bool _canResend = false;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _canResend = false;
      _secondsLeft = 60;
    });
    
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        setState(() {
          _canResend = true;
          timer.cancel();
        });
      }
    });
  }

  void _resendEmail() async {
    if (!_canResend) return;
    
    final auth = context.read<AuthProvider>();
    final success = await auth.sendEmailVerification();
    
    if (success && mounted) {
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إرسال رابط التوثيق مجدداً', style: AppTypography.bodyMedium),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ، الرجاء المحاولة لاحقاً', style: AppTypography.bodyMedium),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: () {
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Icon(
                    Icons.mark_email_unread_rounded,
                    size: 80,
                    color: AppColors.electricBlue,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'توثيق البريد الإلكتروني ✉️',
                    style: AppTypography.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لقد أرسلنا رابط توثيق إلى بريدك الإلكتروني.\nالرجاء الضغط على الرابط لتفعيل حسابك.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  AppButton(
                    label: _canResend ? 'إرسال الرابط مجدداً' : 'إرسال مجدداً ($_secondsLeft)',
                    onPressed: _canResend && !auth.isLoading ? _resendEmail : null,
                    variant: AppButtonVariant.outline,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  AppButton(
                    label: 'لقد قمت بالتوثيق',
                    onPressed: () async {
                      // Trigger session refresh to check emailVerified status
                      await auth.initialize();
                    },
                    isLoading: auth.isLoading,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
