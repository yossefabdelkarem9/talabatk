import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabatk/core/theme/app_colors.dart';
import 'package:talabatk/core/theme/app_typography.dart';
import 'package:talabatk/presentation/providers/restaurant_provider.dart';
import 'package:talabatk/presentation/providers/restaurant_state.dart';
import 'package:talabatk/presentation/widgets/restaurant/restaurant_card.dart';

/// Search screen with auto-focused text field, live results, and recent searches.
///
/// Recent searches are persisted via SharedPreferences.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();

  static const String _recentKey = 'search_recent_v1';
  static const int _maxRecent = 8;

  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    // Clear search state when leaving
    if (mounted) {
      context.read<RestaurantProvider>().clearSearch();
    }
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentKey);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<String>();
      if (mounted) setState(() => _recentSearches = list);
    }
  }

  Future<void> _saveRecent(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    setState(() {
      _recentSearches.remove(q);
      _recentSearches.insert(0, q);
      if (_recentSearches.length > _maxRecent) {
        _recentSearches = _recentSearches.take(_maxRecent).toList();
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentKey, jsonEncode(_recentSearches));
  }

  Future<void> _clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
    if (mounted) setState(() => _recentSearches = []);
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) {
      context.read<RestaurantProvider>().clearSearch();
      return;
    }
    _saveRecent(query);
    context.read<RestaurantProvider>().search(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                onChanged: _onSearch,
                style: AppTypography.bodyMedium,
                textInputAction: TextInputAction.search,
                onSubmitted: _onSearch,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مطعم أو وجبة...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  border: InputBorder.none,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  suffixIcon: _ctrl.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _ctrl.clear();
                            context.read<RestaurantProvider>().clearSearch();
                          },
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textTertiary,
                            size: 18,
                          ),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<RestaurantProvider>(
      builder: (_, provider, _) {
        final state = provider.state;

        // Searching (debounce in progress)
        if (state is RestaurantSearching) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.electricBlue),
          );
        }

        // Search results
        if (state is RestaurantSearchResult) {
          if (state.isEmpty) return _buildNoResults(state.query);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final r = state.results[index];
              return RestaurantCard(
                restaurant: r,
                onTap: () => context.push('/restaurants/${r.id}'),
              );
            },
          );
        }

        // Initial / cleared state — show recent searches
        return _buildRecent();
      },
    );
  }

  Widget _buildRecent() {
    if (_recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_rounded,
              color: AppColors.textTertiary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'ابحث عن مطعم أو وجبة',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            children: [
              Text('عمليات البحث الأخيرة',
                  style: AppTypography.titleMedium),
              const Spacer(),
              GestureDetector(
                onTap: _clearRecent,
                child: Text(
                  'مسح الكل',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.electricBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _recentSearches.length,
            itemBuilder: (context, index) {
              final query = _recentSearches[index];
              return ListTile(
                leading: const Icon(
                  Icons.history_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
                title: Text(query, style: AppTypography.bodyMedium),
                trailing: const Icon(
                  Icons.north_west_rounded,
                  color: AppColors.textTertiary,
                  size: 16,
                ),
                onTap: () {
                  _ctrl.text = query;
                  _ctrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: query.length),
                  );
                  _onSearch(query);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoResults(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.textTertiary,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            'لا توجد نتائج لـ "$query"',
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'جرّب كلمات بحث مختلفة',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
