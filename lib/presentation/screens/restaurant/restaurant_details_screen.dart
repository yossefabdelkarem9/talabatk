import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatk/core/theme/app_colors.dart';
import 'package:talabatk/core/theme/app_typography.dart';
import 'package:talabatk/presentation/providers/menu_provider.dart';
import 'package:talabatk/presentation/providers/menu_state.dart';
import 'package:talabatk/presentation/providers/restaurant_provider.dart';
import 'package:talabatk/presentation/providers/restaurant_state.dart';
import 'package:talabatk/domain/entities/menu_item_entity.dart';
import 'package:talabatk/domain/entities/restaurant_entity.dart';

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
        SliverToBoxAdapter(child: _buildMenuSection()),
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
                ? Image.network(
                    restaurant.coverImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, e, s) => Container(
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
                      ? Image.network(restaurant.logoUrl, fit: BoxFit.cover)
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

  Widget _buildMenuSection() {
    return Consumer<MenuProvider>(
      builder: (context, provider, _) {
        final state = provider.state;
        if (state is MenuLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.electricBlue),
            ),
          );
        }
        if (state is MenuError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              state.message,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textTertiary),
              textAlign: TextAlign.center,
            ),
          );
        }
        final grouped = provider.groupedByCategory;
        if (grouped.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                const Icon(Icons.restaurant_menu_rounded,
                    color: AppColors.textTertiary, size: 48),
                const SizedBox(height: 12),
                Text(
                  'لا توجد عناصر في القائمة بعد',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: grouped.entries.map((entry) {
            return _MenuSection(
              categoryId: entry.key,
              items: entry.value,
              onAddToCart: _handleAddToCart,
            );
          }).toList(),
        );
      },
    );
  }

  void _handleAddToCart(MenuItemEntity item) {
    // Module 9 — Cart implementation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${item.name} سيُضاف للسلة في الإصدار القادم 🛒',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: AppColors.electricBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 2),
      ),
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
    required this.onAddToCart,
  });

  final String categoryId;
  final List<MenuItemEntity> items;
  final void Function(MenuItemEntity) onAddToCart;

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
        ...items.map((item) => _MenuItem(item: item, onAdd: onAddToCart)),
      ],
    );
  }
}

// ─── Menu Item Row ─────────────────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.item, required this.onAdd});

  final MenuItemEntity item;
  final void Function(MenuItemEntity) onAdd;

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
              child: Image.network(
                item.imageUrl!,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (ctx, e, s) => const SizedBox.shrink(),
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
          // Add button
          if (item.isAvailable)
            GestureDetector(
              onTap: () => onAdd(item),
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
