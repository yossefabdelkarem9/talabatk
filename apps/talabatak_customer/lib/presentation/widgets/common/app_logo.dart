import 'package:flutter/material.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';

/// Animated Talabatak brand logo with glow effect.
class AppLogo extends StatefulWidget {
  const AppLogo({
    super.key,
    this.size = 80,
    this.showTagline = false,
    this.animate = true,
  });

  final double size;
  final bool showTagline;
  final bool animate;

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _glowAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    if (widget.animate) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) => Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue
                      .withValues(alpha: 0.5 * _glowAnimation.value),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: AppColors.electricBlue
                      .withValues(alpha: 0.2 * _glowAnimation.value),
                  blurRadius: 60,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: child,
          ),
          child: Icon(
            Icons.delivery_dining_rounded,
            size: widget.size * 0.52,
            color: Colors.white,
          ),
        ),
        if (widget.showTagline) ...[
          const SizedBox(height: 20),
          Text(
            AppConstants.appName,
            style: AppTypography.brandName,
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.appTaglineAr,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
