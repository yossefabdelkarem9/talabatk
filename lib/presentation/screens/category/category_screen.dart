import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatk/core/theme/app_colors.dart';
import 'package:talabatk/core/theme/app_typography.dart';
import 'package:talabatk/presentation/providers/category_provider.dart';
import 'package:talabatk/presentation/providers/restaurant_provider.dart';
import 'package:talabatk/presentation/providers/restaurant_state.dart';
import 'package:talabatk/presentation/widgets/restaurant/restaurant_card.dart';

/// Category-filtered restaurant list screen.
///
/// Receives [categoryId] from GoRouter path parameters.
/// Displays only restaurants belonging to that category.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RestaurantProvider>().filterByCategory(widget.categoryId);
    });
  }

  @override
  void dispose() {
    // Restore full feed when leaving
    if (mounted) {
      context.read<RestaurantProvider>().filterByCategory(null);
    }
    super.dispose();
  }

  String _categoryName() {
    final cats = context.read<CategoryProvider>().categories;
    final match = cats.where((c) => c.id == widget.categoryId).toList();
    return match.isNotEmpty ? match.first.name : widget.categoryId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
        title: Text(_categoryName(), style: AppTypography.titleLarge),
        centerTitle: false,
      ),
      body: Consumer<RestaurantProvider>(
        builder: (_, provider, _) {
          final state = provider.state;

          if (state is RestaurantLoading) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, _) => const RestaurantCardSkeleton(),
            );
          }

          final list = provider.restaurants;

          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.textTertiary,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'لا توجد مطاعم في هذا الصنف',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final r = list[index];
              return RestaurantCard(
                restaurant: r,
                onTap: () => context.push('/restaurants/${r.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
