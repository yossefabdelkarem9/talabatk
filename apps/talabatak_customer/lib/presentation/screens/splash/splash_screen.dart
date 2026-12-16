import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/di/service_locator.dart' as di;
import 'package:talabatak_customer/core/services/role_resolver.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/app_logo.dart';

/// Talabatak splash screen — the **single initialization trigger** for auth.
///
/// ─── Architectural Role ───────────────────────────────────────────────
/// This screen is the gatekeeper between "app launched" and "router ready".
/// It is responsible for calling [AuthProvider.initialize()] at exactly the
/// right moment: after the widget tree is fully mounted and GoRouter has
/// registered its [refreshListenable] listener.
///
/// ─── Why initState + addPostFrameCallback? ───────────────────────────
/// • [initState] is too early — the widget is mounted but the first frame
///   has not been rendered; GoRouter's listener may not be active yet.
/// • [addPostFrameCallback] guarantees execution AFTER the first frame is
///   committed to the screen, at which point GoRouter is fully operational
///   and will not miss any [notifyListeners] call.
///
/// ─── Navigation ───────────────────────────────────────────────────────
/// This screen NEVER calls [context.go] or [Navigator.push] directly.
/// Navigation is 100% driven by [RouteGuard.redirect] reacting to
/// [AuthProvider.state] changes. The screen simply waits and plays its
/// animations until GoRouter replaces it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const String _tag = 'SplashScreen';

  late final AnimationController _entryController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _versionFade;

  String? _roleResolutionError;
  bool _isResolvingRole = false;

  @override
  void initState() {
    super.initState();

    // ── Animations setup ────────────────────────────────────────────
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeIn),
      ),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entryController,
            curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
          ),
        );
    _versionFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );

    _entryController.forward();

    // ── Deferred Auth Initialization ────────────────────────────────
    // Wait until the first frame is fully rendered before initializing auth.
    // At this point the widget tree is mounted, MaterialApp.router has built,
    // GoRouter has called router.redirect once, and its refreshListenable is
    // active — so no notification will be missed.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _initializeAuth();
    });
  }

  Future<void> _initializeAuth() async {
    if (!mounted) return;
    AppLogger.info(
      'SplashScreen: triggering AuthProvider.initialize()',
      tag: _tag,
    );
    final auth = context.read<AuthProvider>();
    await auth.initialize();
    if (!mounted) return;
    // ─── Unified App (U1): resolve the role once per session ─────────
    // Admin claim → merchant ownership → driver doc → customer. The
    // result is stored on AuthProvider and sync-read by RouteGuard, so
    // the router lands each role in its own hub automatically.
    if (auth.isAuthenticated && auth.userRole == null) {
      await _resolveRole(auth);
    }
    // GoRouter's AuthRouterBridge picks up the state change and
    // calls redirect() automatically — no manual navigation needed here.
  }

  Future<void> _resolveRole(AuthProvider auth) async {
    final uid = auth.currentUser?.uid;
    if (!mounted || uid == null || _isResolvingRole) return;

    setState(() {
      _isResolvingRole = true;
      _roleResolutionError = null;
    });

    try {
      final role = await di.sl<RoleResolver>().resolve();
      if (mounted && auth.currentUser?.uid == uid) {
        auth.setUserRole(role);
      }
    } on RoleResolutionException catch (error, stackTrace) {
      AppLogger.error(
        'Role resolution failed at ${error.stage}',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _roleResolutionError =
              'تعذر التحقق من صلاحيات الحساب. تحقق من الاتصال ثم أعد المحاولة.';
        });
      }
    } finally {
      if (mounted) setState(() => _isResolvingRole = false);
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Ambient Glow Background ──────────────────────────────
          _buildAmbientBackground(),

          // ── Main Content ─────────────────────────────────────────
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo with scale + fade entry
                AnimatedBuilder(
                  animation: _entryController,
                  builder: (context, child) => FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(scale: _logoScale, child: child),
                  ),
                  child: const AppLogo(size: 100, animate: true),
                ),
                const SizedBox(height: 28),

                // Brand name + tagline with slide + fade entry
                AnimatedBuilder(
                  animation: _entryController,
                  builder: (context, child) => FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(position: _textSlide, child: child),
                  ),
                  child: Column(
                    children: [
                      Text(
                        AppConstants.appName,
                        style: AppTypography.displayMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConstants.appTaglineAr,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                if (_roleResolutionError case final error?)
                  _buildRoleResolutionError(error)
                else
                  _buildLoadingIndicator(),
              ],
            ),
          ),

          // ── Version Footer ───────────────────────────────────────
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _versionFade,
              child: Column(
                children: [
                  Text(
                    'الإصدار ${AppConstants.appVersion}',
                    style: AppTypography.caption,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'جميع الحقوق محفوظة © طلباتك 2025',
                    style: AppTypography.caption.copyWith(fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Loading spinner — shown while [AuthState] is Initial or Loading.
  /// Fades out once auth resolves (before GoRouter navigates away).
  Widget _buildLoadingIndicator() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final isResolving =
            _isResolvingRole ||
            auth.state is AuthInitial ||
            auth.state is AuthLoading;
        return AnimatedOpacity(
          opacity: isResolving ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 400),
          child: const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              color: AppColors.electricBlue,
              strokeWidth: 2.5,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmbientBackground() {
    return Stack(
      children: [
        // Top-left blue glow
        Positioned(
          top: -60,
          left: -40,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.electricBlue.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Bottom-right orange glow
        Positioned(
          bottom: -80,
          right: -60,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.orangeAccent.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleResolutionError(String message) {
    return Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => _resolveRole(context.read<AuthProvider>()),
          child: const Text('إعادة المحاولة'),
        ),
        TextButton(
          onPressed: () async {
            await context.read<AuthProvider>().signOut();
          },
          child: const Text('تسجيل الخروج'),
        ),
      ],
    );
  }
}
