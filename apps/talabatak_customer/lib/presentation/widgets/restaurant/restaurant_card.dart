import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/restaurant_entity.dart';

/// Reusable restaurant card used in feeds, search results, and category views.
///
/// Displays logo, cover image, name, rating, delivery fee, estimated time,
/// and open/closed badge. Top-rated restaurants (rating ≥ 4.5) get an
/// orange accent border.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  final RestaurantEntity restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'مقهى ${restaurant.name}, التقييم ${restaurant.rating.toStringAsFixed(1)}',
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: restaurant.isTopRated
                  ? AppColors.orangeAccent.withValues(alpha: 0.6)
                  : AppColors.border,
              width: restaurant.isTopRated ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCover(),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover() {
    return Stack(
      children: [
        // Cover image
        ClipRRect(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
          child: AspectRatio(
            aspectRatio: 16 / 7,
            child: restaurant.coverImageUrl != null &&
                    restaurant.coverImageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: restaurant.coverImageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (ctx, url, error) => _coverPlaceholder(),
                    placeholder: (context, url) => _coverPlaceholder(),
                  )
                : _coverPlaceholder(),
          ),
        ),
        // Open/Closed badge
        Positioned(
          top: 10,
          right: 10,
          child: _StatusBadge(isOpen: restaurant.isOpen),
        ),
        // Top-rated crown
        if (restaurant.isTopRated)
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.orangeAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'مميز',
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      color: AppColors.surfaceElevated,
      child: const Center(
        child: Icon(
          Icons.restaurant_rounded,
          color: AppColors.textTertiary,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          _Logo(url: restaurant.logoUrl),
          const SizedBox(width: 10),
          // Name + meta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.name,
                  style: AppTypography.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (restaurant.description != null &&
                    restaurant.description!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    restaurant.description!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                _buildMeta(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeta() {
    return Row(
      children: [
        // Rating
        const Icon(Icons.star_rounded,
            color: Color(0xFFFFC107), size: 14),
        const SizedBox(width: 3),
        Text(
          restaurant.rating.toStringAsFixed(1),
          style: AppTypography.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          ' (${restaurant.reviewsCount})',
          style: AppTypography.caption
              .copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(width: 10),
        // Delivery fee
        const Icon(Icons.delivery_dining_rounded,
            color: AppColors.textTertiary, size: 13),
        const SizedBox(width: 3),
        Text(
          restaurant.deliveryFeeDisplay,
          style: AppTypography.caption
              .copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 10),
        // Time
        const Icon(Icons.schedule_rounded,
            color: AppColors.textTertiary, size: 13),
        const SizedBox(width: 3),
        Text(
          restaurant.estimatedTimeDisplay,
          style: AppTypography.caption
              .copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

// ─── Logo Widget ───────────────────────────────────────────────────────

class _Logo extends StatelessWidget {
  const _Logo({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: url.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (ctx, url, error) => const Icon(
                  Icons.store_rounded,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                placeholder: (context, url) => const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            : const Icon(
                Icons.store_rounded,
                color: AppColors.textTertiary,
                size: 22,
              ),
      ),
    );
  }
}

// ─── Status Badge ──────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isOpen});
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOpen
            ? AppColors.success.withValues(alpha: 0.9)
            : AppColors.error.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'مفتوح' : 'مغلق',
        style: AppTypography.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────

/// Shimmer-style skeleton placeholder for [RestaurantCard].
class RestaurantCardSkeleton extends StatefulWidget {
  const RestaurantCardSkeleton({super.key});

  @override
  State<RestaurantCardSkeleton> createState() =>
      _RestaurantCardSkeletonState();
}

class _RestaurantCardSkeletonState
    extends State<RestaurantCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final shimmer = Color.lerp(
          AppColors.surfaceElevated,
          AppColors.border,
          _anim.value,
        )!;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover placeholder
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: AspectRatio(
                  aspectRatio: 16 / 7,
                  child: Container(color: shimmer),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Logo placeholder
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: shimmer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                              height: 14,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: shimmer,
                                borderRadius: BorderRadius.circular(6),
                              )),
                          const SizedBox(height: 8),
                          Container(
                              height: 10,
                              width: 160,
                              decoration: BoxDecoration(
                                color: shimmer,
                                borderRadius: BorderRadius.circular(6),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
