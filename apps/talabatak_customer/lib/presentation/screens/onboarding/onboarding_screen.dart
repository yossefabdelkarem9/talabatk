import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';

/// Talabatak onboarding screen — shown once on first launch.
///
/// On completion (or skip), persists [AppConstants.prefKeyOnboardingDone]
/// via SharedPreferences and navigates to login.
/// GoRouter guard ensures this is never shown to authenticated users.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late final AnimationController _entryController;
  late final Animation<double> _entryFade;

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      icon: Icons.delivery_dining_rounded,
      iconColor: AppColors.electricBlue,
      title: 'توصيل فائق السرعة',
      subtitle:
          'اطلب من أفضل المطاعم والمحلات القريبة منك\nونوصلك في أسرع وقت ممكن',
      gradientColors: [Color(0xFF0A84FF), Color(0xFF0044CC)],
    ),
    _OnboardingData(
      icon: Icons.location_on_rounded,
      iconColor: AppColors.orangeAccent,
      title: 'تابع طلبك مباشرة',
      subtitle:
          'تابع موقع الطلب وحركة المندوب على الخريطة\nفي الوقت الفعلي لحظةً بلحظة',
      gradientColors: [Color(0xFFFF8A00), Color(0xFFCC5500)],
    ),
    _OnboardingData(
      icon: Icons.payment_rounded,
      iconColor: AppColors.success,
      title: 'طرق دفع متعددة',
      subtitle:
          'ادفع نقداً أو بالبطاقة أو عبر المحافظ الإلكترونية\nبأمان تام وسهولة كاملة',
      gradientColors: [Color(0xFF00C853), Color(0xFF007A32)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _entryFade = CurvedAnimation(
        parent: _entryController, curve: Curves.easeIn);
    _entryController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefKeyOnboardingDone, true);
    if (mounted) context.go(RouteConstants.login);
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _entryFade,
        child: Stack(
          children: [
            // ── Pages ───────────────────────────────────────────────
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) =>
                  _OnboardingPage(data: _pages[index]),
            ),

            // ── Skip button (top right) ──────────────────────────────
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 20,
              child: TextButton(
                onPressed: _currentPage == _pages.length - 1
                    ? null
                    : _completeOnboarding,
                child: AnimatedOpacity(
                  opacity: _currentPage < _pages.length - 1 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    'تخطي',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom controls ──────────────────────────────────────
            Positioned(
              bottom: MediaQuery.paddingOf(context).bottom + 32,
              left: 24,
              right: 24,
              child: _buildBottomControls(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    final isLastPage = _currentPage == _pages.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Page indicator
        _PageIndicator(
          count: _pages.length,
          current: _currentPage,
          activeColor: _pages[_currentPage].iconColor,
        ),
        const SizedBox(height: 32),

        // Next / Get Started button
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: GestureDetector(
            key: ValueKey(isLastPage),
            onTap: _nextPage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _pages[_currentPage].gradientColors,
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _pages[_currentPage].iconColor.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  isLastPage ? 'ابدأ الآن' : 'التالي',
                  style: AppTypography.buttonLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Onboarding Page ──────────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          SizedBox(height: size.height * 0.12),

          // Illustration area
          _IllustrationArea(data: data, size: size.height * 0.36),

          SizedBox(height: size.height * 0.06),

          // Title
          Text(
            data.title,
            style: AppTypography.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // Subtitle
          Text(
            data.subtitle,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.8,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _IllustrationArea extends StatelessWidget {
  const _IllustrationArea({required this.data, required this.size});

  final _OnboardingData data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          Container(
            width: size * 0.88,
            height: size * 0.88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  data.iconColor.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Inner circle
          Container(
            width: size * 0.6,
            height: size * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: data.gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: data.iconColor.withValues(alpha: 0.3),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Icon(
              data.icon,
              size: size * 0.28,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Page Indicator ───────────────────────────────────────────────────

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({
    required this.count,
    required this.current,
    required this.activeColor,
  });

  final int count;
  final int current;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? activeColor : AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ─── Data Class ───────────────────────────────────────────────────────

class _OnboardingData {
  const _OnboardingData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
}
