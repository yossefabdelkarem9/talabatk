import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/restaurant_entity.dart';
import 'package:talabatak_customer/presentation/providers/address_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/category_provider.dart';
import 'package:talabatak_customer/presentation/providers/category_state.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_state.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_provider.dart';
import 'package:talabatak_customer/presentation/providers/cart_provider.dart';
import 'package:talabatak_customer/presentation/screens/profile/profile_screen.dart';
import 'package:talabatak_customer/presentation/screens/order/orders_screen.dart';
import 'package:talabatak_customer/presentation/widgets/restaurant/restaurant_card.dart';
import 'package:talabatak_customer/presentation/widgets/category/category_skeleton.dart';
import 'package:talabatak_customer/presentation/widgets/common/empty_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/error_state.dart';

/// Home screen — the main feed of Talabatak.
///
/// ─── Sections ───────────────────────────────────────────────────────────
/// 1. Greeting header + default address + notification bell
/// 2. Search bar (navigates to SearchScreen on tap)
/// 3. Category horizontal scroll
/// 4. Popular restaurants horizontal scroll
/// 5. All restaurants vertical feed (filtered by selected category)
/// 6. Pull-to-refresh
/// 7. Shimmer loading state
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0;
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;

  static const List<_TabItem> _tabs = [
    _TabItem(icon: Icons.home_rounded, label: 'الرئيسية'),
    _TabItem(icon: Icons.receipt_long_rounded, label: 'طلباتي'),
    _TabItem(icon: Icons.location_on_rounded, label: 'عناويني'),
    _TabItem(icon: Icons.person_rounded, label: 'حسابي'),
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeIn);
    _entryCtrl.forward();

    // Initialize providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoryProvider>().initialize();
      context.read<RestaurantProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: _buildContent()),
        bottomNavigationBar: _buildBottomNav(),
        floatingActionButton: Consumer<CartProvider>(
          builder: (context, provider, _) {
            final cart = provider.cart;
            if (cart == null || cart.isEmpty) return const SizedBox.shrink();

            return FloatingActionButton.extended(
              onPressed: () => context.push(RouteConstants.cart),
              backgroundColor: AppColors.electricBlue,
              icon: const Icon(Icons.shopping_cart_rounded, color: Colors.white),
              label: Text(
                '${cart.itemCount} عناصر • ${cart.grandTotal.toStringAsFixed(2)} ج.م',
                style: AppTypography.titleMedium.copyWith(color: Colors.white),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent() {
    return switch (_selectedTab) {
      0 => _buildHomeFeed(),
      1 => const OrdersScreen(isNested: true),
      2 => _buildAddressesTab(),
      3 => const ProfileScreen(isNested: true),
      _ => _buildComingSoon(_tabs[_selectedTab].label),
    };
  }

  // ─── Home Feed ───────────────────────────────────────────────────────

  Widget _buildHomeFeed() {
    return RefreshIndicator(
      color: AppColors.electricBlue,
      backgroundColor: AppColors.surface,
      onRefresh: () async {
        await context.read<RestaurantProvider>().refresh();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSearchBar()),
          SliverToBoxAdapter(child: _buildCategorySection()),
          SliverToBoxAdapter(child: _buildPopularSection()),
          SliverToBoxAdapter(child: _buildAllRestaurantsHeader()),
          _buildRestaurantFeed(),
          const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
        ],
      ),
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Consumer2<AuthProvider, AddressProvider>(
        builder: (_, auth, addresses, _) {
          final user = auth.currentUser;
          final defaultAddr = addresses.defaultAddress;
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً، ${(user?.displayName ?? '').split(' ').firstOrNull ?? 'مستخدم'} 👋',
                      style: AppTypography.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => context.push(RouteConstants.addresses),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.electricBlue,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              defaultAddr?.addressLine1 ?? 'أضف عنوان للتوصيل',
                              style: AppTypography.caption.copyWith(
                                color: defaultAddr != null
                                    ? AppColors.textSecondary
                                    : AppColors.electricBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(
                            Icons.expand_more_rounded,
                            color: AppColors.textTertiary,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Notification bell
              _NotificationButton(),
            ],
          );
        },
      ),
    );
  }

  // ─── Search Bar ──────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GestureDetector(
        onTap: () => context.push(RouteConstants.search),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: AppColors.textTertiary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'ابحث عن مطعم أو وجبة...',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Category Section ─────────────────────────────────────────────────

  Widget _buildCategorySection() {
    return Consumer<CategoryProvider>(
      builder: (_, provider, _) {
        final state = provider.state;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Text('الأصناف', style: AppTypography.titleMedium),
            ),
            SizedBox(
              height: 88,
              child: switch (state) {
                CategoryLoading() => _buildCategorySkeletons(),
                CategoryLoaded s => _buildCategoryChips(s.categories),
                _ => _buildCategoryChips([]),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryChips(List<dynamic> categories) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return Consumer<RestaurantProvider>(
      builder: (_, provider, _) {
        final selected = provider.selectedCategoryId;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final isSelected = cat.id == selected;
            return GestureDetector(
              onTap: () => provider.filterByCategory(
                isSelected ? null : cat.id,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 66,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.electricBlue
                      : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.electricBlue
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cat.icon, style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      cat.name,
                      style: AppTypography.labelSmall.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCategorySkeletons() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, _) => const CategorySkeleton(),
    );
  }

  // ─── Popular Section ──────────────────────────────────────────────────

  Widget _buildPopularSection() {
    return Consumer<RestaurantProvider>(
      builder: (_, provider, _) {
        final state = provider.state;
        final popular = provider.popularRestaurants;
        if (popular.isEmpty && state is! RestaurantLoading) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Text('مطاعم مشهورة', style: AppTypography.titleMedium),
            ),
            SizedBox(
              height: 200,
              child: state is RestaurantLoading && popular.isEmpty
                  ? _buildHorizontalSkeletons()
                  : _buildHorizontalRestaurantList(popular),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHorizontalRestaurantList(List<RestaurantEntity> list) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final r = list[index];
        return SizedBox(
          width: 240,
          child: RestaurantCard(
            restaurant: r,
            onTap: () => context.push(
              '/restaurants/${r.id}',
            ),
          ),
        );
      },
    );
  }

  Widget _buildHorizontalSkeletons() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (_, _) => const SizedBox(
        width: 240,
        child: RestaurantCardSkeleton(),
      ),
    );
  }

  // ─── All Restaurants ─────────────────────────────────────────────────

  Widget _buildAllRestaurantsHeader() {
    return Consumer<RestaurantProvider>(
      builder: (_, provider, _) {
        final selected = provider.selectedCategoryId;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Text(
                selected != null ? 'المطاعم المفلترة' : 'جميع المطاعم',
                style: AppTypography.titleMedium,
              ),
              if (selected != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => provider.filterByCategory(null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlueGlow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'إزالة الفلتر',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.electricBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRestaurantFeed() {
    return Consumer<RestaurantProvider>(
      builder: (_, provider, _) {
        final state = provider.state;

        if (state is RestaurantLoading) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, _) => const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: RestaurantCardSkeleton(),
              ),
              childCount: 4,
            ),
          );
        }

        if (state is RestaurantError && !state.hasPreviousData) {
          return SliverToBoxAdapter(
            child: ErrorState(
              message: state.message,
              onRetry: () => provider.refresh(),
            ),
          );
        }

        final list = provider.restaurants;

        if (list.isEmpty) {
          return SliverToBoxAdapter(child: _buildEmpty());
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final r = list[index];
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: RestaurantCard(
                  restaurant: r,
                  onTap: () => context.push('/restaurants/${r.id}'),
                ),
              );
            },
            childCount: list.length,
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: EmptyState(
        icon: Icons.storefront_outlined,
        title: 'لا توجد مطاعم',
        message: 'لا توجد مطاعم في هذا الصنف',
      ),
    );
  }

  // ─── Addresses Tab ────────────────────────────────────────────────────

  Widget _buildAddressesTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: AppColors.electricBlue,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text('عناويني', style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.push(RouteConstants.addresses),
            child: const Text('إدارة العناوين'),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoon(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.hourglass_empty_rounded,
            color: AppColors.textTertiary,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            '$title — قريباً',
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Bottom Navigation ────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppColors.bottomNavShadow,
        border: const Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final isSelected = index == _selectedTab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTab = index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.electricBlueGlow
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          _tabs[index].icon,
                          color: isSelected
                              ? AppColors.electricBlue
                              : AppColors.textTertiary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _tabs[index].label,
                        style: AppTypography.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.electricBlue
                              : AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── Notification Button ──────────────────────────────────────────────

class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Icon(
        Icons.notifications_outlined,
        color: AppColors.textPrimary,
        size: 22,
      ),
    );
  }
}

// ─── Tab Item ─────────────────────────────────────────────────────────

class _TabItem {
  const _TabItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}
