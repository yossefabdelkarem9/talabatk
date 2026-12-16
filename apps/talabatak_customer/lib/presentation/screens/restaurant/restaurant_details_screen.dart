import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/providers/menu_provider.dart';
import 'package:talabatak_customer/presentation/providers/menu_state.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_state.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_provider.dart';
import 'package:talabatak_customer/presentation/providers/cart_provider.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';
import 'package:talabatak_customer/domain/entities/menu_item_entity.dart';
import 'package:talabatak_customer/domain/entities/restaurant_entity.dart';
import 'package:talabatak_customer/presentation/widgets/restaurant/menu_item_skeleton.dart';
import 'package:talabatak_customer/presentation/widgets/common/empty_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/error_state.dart';

/// Restaurant detail screen with sliver app bar, menu sections, and add-to-cart.
///
/// ─── Cart Note ──────────────────────────────────────────────────────────
/// "أضف للسلة" currently shows a SnackBar only.
/// Full cart state machine is implemented in Module 9.
class RestaurantDetailsScreen extends StatefulWidget {
  const RestaurantDetailsScreen({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  State<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState
    extends State<RestaurantDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RestaurantProvider>().loadRestaurantDetail(
            widget.restaurantId,
          );
      context.read<MenuProvider>().loadMenu(widget.restaurantId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<RestaurantProvider>(
        builder: (context, provider, _) {
          final state = provider.state;
          if (state is RestaurantDetailLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.electricBlue,
              ),
            );
          }
          if (state is RestaurantError) {
            return _buildError(state.message);
          }
          final restaurant = provider.currentRestaurant;
          if (restaurant == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.electricBlue,
              ),
            );
          }
          return _buildContent(restaurant);
        },
      ),
    );
  }

  Widget _buildContent(RestaurantEntity restaurant) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(restaurant),
        SliverToBoxAdapter(child: _buildRestaurantInfo(restaurant)),
        SliverToBoxAdapter(child: _buildMenuSection(restaurant)),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  // ─── Sliver AppBar ────────────────────────────────────────────────────

  SliverAppBar _buildSliverAppBar(RestaurantEntity restaurant) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.surface,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Cover image
            restaurant.coverImageUrl != null
                ? CachedNetworkImage(
                    imageUrl: restaurant.coverImageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (ctx, url, error) => Container(
                      color: AppColors.surfaceElevated,
                    ),
                    placeholder: (context, url) => Container(
                      color: AppColors.surfaceElevated,
                    ),
                  )
                : Container(color: AppColors.surfaceElevated),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Restaurant Info ──────────────────────────────────────────────────

  Widget _buildRestaurantInfo(RestaurantEntity restaurant) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Logo
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: restaurant.logoUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: restaurant.logoUrl,
                          fit: BoxFit.cover,
                          errorWidget: (ctx, url, error) => const Icon(Icons.store_rounded, color: AppColors.textTertiary),
                        )
                      : const Icon(Icons.store_rounded,
                          color: AppColors.textTertiary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant.name, style: AppTypography.titleLarge),
                    if (restaurant.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        restaurant.description!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats row
          Row(
            children: [
              _StatChip(
                icon: Icons.star_rounded,
                label: restaurant.rating.toStringAsFixed(1),
                iconColor: const Color(0xFFFFC107),
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.delivery_dining_rounded,
                label: restaurant.deliveryFeeDisplay,
                iconColor: AppColors.electricBlue,
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.schedule_rounded,
                label: restaurant.estimatedTimeDisplay,
                iconColor: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.shopping_cart_outlined,
                label: 'حد أدنى ${restaurant.minimumOrder.toStringAsFixed(0)} ج.م',
                iconColor: AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Menu Section ─────────────────────────────────────────────────────

  Widget _buildMenuSection(RestaurantEntity restaurant) {
    return Consumer<MenuProvider>(
      builder: (context, provider, _) {
        final state = provider.state;
        if (state is MenuLoading) {
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, _) => const MenuItemSkeleton(),
          );
        }
        if (state is MenuError) {
          return ErrorState(
            message: state.message,
            onRetry: () => provider.loadMenu(restaurant.id),
          );
        }
        final grouped = provider.groupedByCategory;
        if (grouped.isEmpty) {
          return const EmptyState(
            icon: Icons.restaurant_menu_rounded,
            title: 'قائمة الطعام فارغة',
            message: 'لا توجد عناصر في القائمة بعد',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: grouped.entries.map((entry) {
            return _MenuSection(
              categoryId: entry.key,
              items: entry.value,
              restaurant: restaurant,
              onAddToCart: _handleAddToCart,
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _handleAddToCart(MenuItemEntity item, RestaurantEntity restaurant) async {
    final cartProvider = context.read<CartProvider>();
    
    if (!cartProvider.canAddItem(restaurant.id)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('تنبيه', style: AppTypography.titleLarge),
          content: Text(
            'لديك عناصر من مطعم آخر. هل تريد تفريغ السلة وإضافة هذا المنتج؟',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('إلغاء', style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text('تفريغ وإضافة', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
            ),
          ],
        ),
      );

      if (confirm != true) return;
      await cartProvider.clearCart();
    }

    final cartItem = CartItemEntity(
      menuItemId: item.id,
      merchantId: restaurant.id,
      name: item.name,
      imageUrl: item.imageUrl,
      unitPrice: item.effectivePrice,
      quantity: 1,
    );

    await cartProvider.addItem(
      item: cartItem,
      merchantName: restaurant.name,
      merchantImage: restaurant.logoUrl.isNotEmpty ? restaurant.logoUrl : null,
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 48),
          const SizedBox(height: 12),
          Text(message, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}

// ─── Menu Section ─────────────────────────────────────────────────────

class _MenuSection extends StatelessWidget {
  const _MenuSection({
    required this.categoryId,
    required this.items,
    required this.restaurant,
    required this.onAddToCart,
  });

  final String categoryId;
  final List<MenuItemEntity> items;
  final RestaurantEntity restaurant;
  final void Function(MenuItemEntity, RestaurantEntity) onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text(
            categoryId, // categoryId shown as section title
            style: AppTypography.titleMedium,
          ),
        ),
        ...items.map((item) => _MenuItem(item: item, restaurant: restaurant, onAdd: onAddToCart)),
      ],
    );
  }
}

// ─── Menu Item Row ─────────────────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.item, required this.restaurant, required this.onAdd});

  final MenuItemEntity item;
  final RestaurantEntity restaurant;
  final void Function(MenuItemEntity, RestaurantEntity) onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Item image
          if (item.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl!,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorWidget: (ctx, url, error) => const SizedBox.shrink(),
                placeholder: (context, url) => Container(width: 72, height: 72, color: AppColors.surfaceElevated),
              ),
            ),
          if (item.imageUrl != null) const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTypography.titleMedium),
                if (item.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description!,
                    style: AppTypography.caption
                        .copyWith(color: AppColors.textTertiary),
                    maxLines: 2,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      item.priceDisplay,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.electricBlue,
                      ),
                    ),
                    if (item.hasDiscount) ...[
                      const SizedBox(width: 8),
                      Text(
                        item.originalPriceDisplay,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-${item.discountPercentage}%',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Add button / Quantity controls
          if (item.isAvailable)
            Consumer<CartProvider>(
              builder: (context, cartProvider, _) {
                final qty = cartProvider.getQuantity(item.id);
                if (qty > 0) {
                  return Row(
                    children: [
                      GestureDetector(
                        onTap: () => cartProvider.decreaseQuantity(item.id),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.electricBlue),
                          ),
                          child: const Icon(Icons.remove_rounded, color: AppColors.electricBlue, size: 20),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        child: Text(
                          '$qty',
                          textAlign: TextAlign.center,
                          style: AppTypography.titleMedium,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => cartProvider.increaseQuantity(item.id),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.electricBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  );
                }
                
                return GestureDetector(
                  onTap: () => onAdd(item, restaurant),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                );
              },
            )
          else
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'غير متاح',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textTertiary),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Stat Chip ────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
