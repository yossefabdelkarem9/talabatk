import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../providers/cart_provider.dart';
import '../../providers/cart_state.dart';
import '../../widgets/buttons/app_button.dart';
import '../../../domain/entities/cart_item_entity.dart';
import 'package:talabatak_customer/presentation/widgets/common/empty_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/error_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text('سلة المشتريات', style: AppTypography.titleLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, provider, _) {
              if (provider.cart == null || provider.cart!.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surface,
                      title: Text('تفريغ السلة', style: AppTypography.titleLarge),
                      content: Text('هل أنت متأكد من مسح جميع العناصر؟', style: AppTypography.bodyMedium),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text('إلغاء', style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: Text('تفريغ', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await provider.clearCart();
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, provider, _) {
          final state = provider.state;
          if (state is CartLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.electricBlue));
          }
          if (state is CartError) {
            return ErrorState(
              message: state.failure.message,
              onRetry: () => provider.loadCart(),
            );
          }
          if (provider.cart == null || provider.cart!.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildCartContent(context, provider);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyState(
      icon: Icons.shopping_cart_outlined,
      title: 'سلة المشتريات فارغة',
      message: 'تصفح المطاعم واكتشف أشهى المأكولات',
      actionLabel: 'ابدأ الطلب الآن',
      onAction: () => context.go('/'),
    );
  }

  Widget _buildCartContent(BuildContext context, CartProvider provider) {
    final cart = provider.cart!;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Merchant Groups
                ...cart.merchantGroups.map((group) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            if (group.merchantImage != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: group.merchantImage!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorWidget: (ctx, e, s) => const SizedBox(width: 50, height: 50),
                                ),
                              )
                            else
                              const Icon(Icons.store_rounded, color: AppColors.textTertiary, size: 40),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('طلب من', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                                  Text(group.merchantName, style: AppTypography.titleMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...group.items.map((item) => _CartItemRow(item: item, provider: provider)),
                    ],
                  ),
                )),
                const SizedBox(height: 8),
                // Order Summary
                Text('ملخص الطلب', style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'المجموع الفرعي', value: '${cart.subtotal.toStringAsFixed(2)} ج.م'),
                      const SizedBox(height: 12),
                      _SummaryRow(label: 'إجمالي رسوم التوصيل', value: '${cart.deliveryFee.toStringAsFixed(2)} ج.م'),
                      if (cart.taxes > 0) ...[
                        const SizedBox(height: 12),
                        _SummaryRow(label: 'الضرائب', value: '${cart.taxes.toStringAsFixed(2)} ج.م'),
                      ],
                      const Divider(color: AppColors.border, height: 32),
                      _SummaryRow(
                        label: 'الإجمالي',
                        value: '${cart.grandTotal.toStringAsFixed(2)} ج.م',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Checkout Section
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                offset: const Offset(0, -4),
                blurRadius: 16,
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: AppButton(
              label: 'متابعة الدفع',
              onPressed: () {
                context.push(RouteConstants.checkout);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item, required this.provider});

  final CartItemEntity item;
  final CartProvider provider;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (item.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorWidget: (ctx, url, error) => const SizedBox(width: 60, height: 60),
                placeholder: (context, url) => Container(width: 60, height: 60, color: AppColors.surfaceElevated),
              ),
            ),
          if (item.imageUrl != null) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${item.totalPrice.toStringAsFixed(2)} ج.م',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.electricBlue),
                ),
              ],
            ),
          ),
          // Quantity Controls
          Row(
            children: [
              GestureDetector(
                onTap: () => provider.decreaseQuantity(item.menuItemId),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(item.quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded, color: item.quantity == 1 ? AppColors.error : AppColors.textPrimary, size: 18),
                ),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
              ),
              GestureDetector(
                onTap: () => provider.increaseQuantity(item.menuItemId),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.add_rounded, color: AppColors.textPrimary, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.isTotal = false});

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal ? AppTypography.titleLarge : AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: isTotal ? AppTypography.titleLarge.copyWith(color: AppColors.electricBlue) : AppTypography.titleMedium,
        ),
      ],
    );
  }
}
