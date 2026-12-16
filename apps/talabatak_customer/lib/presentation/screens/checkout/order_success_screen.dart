import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.electricBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.surface,
                  size: 64,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'تم إرسال طلبك بنجاح',
                style: AppTypography.headlineSmall.copyWith(color: AppColors.electricBlue),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'رقم الطلب: #${order.id.substring(0, 8).toUpperCase()}',
                style: AppTypography.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'وقت التوصيل المتوقع: خلال 45 دقيقة',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const Spacer(),
              AppButton(
                label: 'عرض الطلب',
                onPressed: () {
                  context.go(RouteConstants.orders); // Navigate to Orders tab
                  // Or navigate to specific order details:
                  // context.push(RouteConstants.orderDetails.replaceAll(':id', order.id));
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go(RouteConstants.home),
                child: Text(
                  'العودة للرئيسية',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.electricBlue),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
