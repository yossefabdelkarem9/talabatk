import 'package:flutter/material.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';

/// Talabatak primary action button.
///
/// Variants: [AppButtonVariant.primary], [secondary], [outline], [text]
/// Built-in loading state, disabled state, press scale animation.
enum AppButtonVariant { primary, secondary, outline, ghost }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.enabled = true,
    this.icon,
    this.width,
    this.height = 56.0,
    this.borderRadius,
    this.fontSize,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool enabled;
  final Widget? icon;
  final double? width;
  final double height;
  final double? borderRadius;
  final double? fontSize;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  bool get _isInteractable =>
      widget.enabled && !widget.isLoading && widget.onPressed != null;

  void _onTapDown(TapDownDetails _) {
    if (_isInteractable) _scaleController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (_isInteractable) {
      _scaleController.reverse();
    }
  }

  void _onTapCancel() {
    _scaleController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: Semantics(
        button: true,
        label: widget.label,
        enabled: _isInteractable,
        onTap: _isInteractable ? widget.onPressed : null,
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: _isInteractable ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width ?? double.infinity,
            height: widget.height,
            decoration: _buildDecoration(),
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    final radius = BorderRadius.circular(widget.borderRadius ?? 16);
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return BoxDecoration(
          gradient: _isInteractable ? AppColors.primaryGradient : null,
          color: _isInteractable ? null : AppColors.textDisabled,
          borderRadius: radius,
          boxShadow: _isInteractable ? AppColors.buttonShadow : null,
        );
      case AppButtonVariant.secondary:
        return BoxDecoration(
          gradient: _isInteractable ? AppColors.orangeGradient : null,
          color: _isInteractable ? null : AppColors.textDisabled,
          borderRadius: radius,
          boxShadow: _isInteractable ? AppColors.orangeButtonShadow : null,
        );
      case AppButtonVariant.outline:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: _isInteractable
                ? AppColors.electricBlue
                : AppColors.textDisabled,
            width: 1.5,
          ),
        );
      case AppButtonVariant.ghost:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: radius,
        );
    }
  }

  Widget _buildContent() {
    final textColor = switch (widget.variant) {
      AppButtonVariant.primary => Colors.white,
      AppButtonVariant.secondary => Colors.white,
      AppButtonVariant.outline =>
        _isInteractable ? AppColors.electricBlue : AppColors.textDisabled,
      AppButtonVariant.ghost =>
        _isInteractable ? AppColors.textSecondary : AppColors.textDisabled,
    };

    if (widget.isLoading) {
      return Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: textColor,
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          widget.icon!,
          const SizedBox(width: 10),
        ],
        Text(
          widget.label,
          style: AppTypography.buttonLarge.copyWith(
            color: textColor,
            fontSize: widget.fontSize,
          ),
        ),
      ],
    );
  }
}
