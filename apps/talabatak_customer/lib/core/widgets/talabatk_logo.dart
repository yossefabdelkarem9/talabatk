import 'package:flutter/material.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';

/// Luxurious text-based brand lockup ("طلباتك" + TALABATK).
///
/// Professional placeholder until a real logo asset is provided —
/// swap the [logoGlyph] content for an Image.asset without touching callers.
class TalabatkLogo extends StatelessWidget {
  const TalabatkLogo({
    super.key,
    this.fontSize = 44,
    this.showLatin = true,
    this.light = false,
  });

  /// Size of the Arabic wordmark (px height of the text run).
  final double fontSize;
  final bool showLatin;
  /// Renders a light-on-bright variant (for light theme headers).
  final bool light;

  static const String logoGlyph = 'طلباتك';
  static const String latinMark = 'talabatk';

  @override
  Widget build(BuildContext context) {
    final arabic = Text(
      logoGlyph,
      style: AppTypography.brandName.copyWith(
        fontSize: fontSize,
        height: 1.1,
      ),
    );

    final wordmark = ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          AppColors.orangeAccent,
          Color(0xFFFFB25A),
          AppColors.electricBlue,
        ],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: arabic,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Soft glow behind the wordmark
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                AppColors.orangeAccent.withValues(alpha: .06),
                AppColors.electricBlue.withValues(alpha: .06),
              ],
            ),
          ),
          child: wordmark,
        ),
        if (showLatin) ...[
          const SizedBox(height: 6),
          Text(
            latinMark.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: fontSize * 0.28,
              fontWeight: FontWeight.w600,
              letterSpacing: 6,
              color: light
                  ? AppColors.textSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
