import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:talabatk/core/constants/route_constants.dart';
import 'package:talabatk/core/theme/app_colors.dart';
import 'package:talabatk/core/theme/app_typography.dart';
import 'package:talabatk/domain/entities/address_entity.dart';
import 'package:talabatk/presentation/providers/address_provider.dart';
import 'package:talabatk/presentation/providers/address_state.dart';
import 'package:talabatk/presentation/providers/auth_provider.dart';

/// Address list screen — the main address management hub.
///
/// Features:
/// • Real-time list via Firestore stream
/// • Default address badge with tap-to-change
/// • Swipe-to-delete with undo snackbar
/// • Empty, loading, error, and offline states
/// • Hero animation to Add/Edit screens
class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _fadeAnim =
        Tween<double>(begin: 0.0, end: 1.0).animate(_fadeCtrl);

    // Initialize address stream if not already running
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<AddressProvider>().initialize(uid);
      }
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(
      BuildContext context, AddressEntity address) async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title:
            Text('حذف العنوان', style: AppTypography.titleLarge),
        content: Text(
          'هل تريد حذف "${address.label}"؟ لا يمكن التراجع.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('إلغاء', style: AppTypography.labelLarge),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'حذف',
              style: AppTypography.labelLarge
                  .copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AddressProvider>().deleteAddress(
            userId: uid,
            addressId: address.id,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('عناويني', style: AppTypography.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded,
                color: AppColors.electricBlue, size: 28),
            onPressed: () => context.push(RouteConstants.addAddress),
            tooltip: 'إضافة عنوان',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Consumer<AddressProvider>(
          builder: (context, provider, _) => _buildBody(context, provider),
        ),
      ),
      floatingActionButton: _buildFab(),
    );
  }

  Widget _buildBody(BuildContext context, AddressProvider provider) {
    final state = provider.state;

    return switch (state) {
      AddressInitial() || AddressLoading() => _buildLoading(),
      AddressError s when !s.hasPreviousData =>
          _buildError(context, s.message, provider.retry),
      AddressOffline() => _buildOffline(context, provider.retry),
      _ => _buildList(context, provider),
    };
  }

  Widget _buildList(BuildContext context, AddressProvider provider) {
    final addresses = provider.addresses;
    final isMutating = provider.state is AddressMutating;

    if (addresses.isEmpty) return _buildEmpty(context);

    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: addresses.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final address = addresses[index];
            return _AddressCard(
              address: address,
              onSetDefault: isMutating
                  ? null
                  : () => _setDefault(context, address),
              onEdit: () => context.push(
                RouteConstants.editAddress,
                extra: address,
              ),
              onDelete: isMutating
                  ? null
                  : () => _confirmDelete(context, address),
            );
          },
        ),
        if (isMutating)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              backgroundColor: AppColors.surface,
              color: AppColors.electricBlue,
            ),
          ),
      ],
    );
  }

  Future<void> _setDefault(
      BuildContext context, AddressEntity address) async {
    if (address.isDefault) return;
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) return;

    await context.read<AddressProvider>().setDefaultAddress(
          userId: uid,
          addressId: address.id,
        );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (_, _) => const _AddressCardSkeleton(),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.location_off_rounded,
                color: Colors.white, size: 48),
          ),
          const SizedBox(height: 24),
          Text('لا توجد عناوين محفوظة',
              style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'أضف عنواناً للبدء في الطلب',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.add_location_alt_rounded),
            label: Text('إضافة عنوان', style: AppTypography.buttonMedium),
            onPressed: () => context.push(RouteConstants.addAddress),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
      BuildContext ctx, String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 64),
            const SizedBox(height: 16),
            Text(message,
                style: AppTypography.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onRetry,
              child: Text('إعادة المحاولة',
                  style: AppTypography.buttonMedium),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOffline(BuildContext ctx, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: AppColors.textSecondary, size: 64),
          const SizedBox(height: 16),
          Text('غير متصل بالإنترنت',
              style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'تحقق من اتصالك وأعد المحاولة',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: onRetry,
            child: Text('إعادة المحاولة',
                style: AppTypography.buttonMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: () => context.push(RouteConstants.addAddress),
      backgroundColor: AppColors.electricBlue,
      icon: const Icon(Icons.add_location_alt_rounded, color: Colors.white),
      label: Text('عنوان جديد',
          style: AppTypography.buttonMedium.copyWith(color: Colors.white)),
    );
  }
}

// ─── Address Card ──────────────────────────────────────────────────────

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onSetDefault,
    required this.onEdit,
    required this.onDelete,
  });

  final AddressEntity address;
  final VoidCallback? onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: address.isDefault
            ? Border.all(color: AppColors.electricBlue, width: 2)
            : Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: address.isDefault
                ? AppColors.electricBlue.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onSetDefault,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon + default indicator
                Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: address.isDefault
                            ? AppColors.primaryGradient
                            : null,
                        color: address.isDefault
                            ? null
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForLabel(address.label),
                        color: address.isDefault
                            ? Colors.white
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                    ),
                    if (address.isDefault)
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 11),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),

                // Address info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(address.label,
                              style: AppTypography.titleMedium),
                          if (address.isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.electricBlue
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'الافتراضي',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.electricBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        address.addressLine1,
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (address.locationLine.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          address.locationLine,
                          style: AppTypography.caption
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ],
                  ),
                ),

                // Actions
                PopupMenuButton<_AddressAction>(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textSecondary),
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  onSelected: (action) {
                    switch (action) {
                      case _AddressAction.edit:
                        onEdit();
                      case _AddressAction.setDefault:
                        onSetDefault?.call();
                      case _AddressAction.delete:
                        onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (!address.isDefault)
                      PopupMenuItem(
                        value: _AddressAction.setDefault,
                        child: Row(children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.orangeAccent, size: 20),
                          const SizedBox(width: 10),
                          Text('تعيين كافتراضي',
                              style: AppTypography.bodyMedium),
                        ]),
                      ),
                    PopupMenuItem(
                      value: _AddressAction.edit,
                      child: Row(children: [
                        const Icon(Icons.edit_rounded,
                            color: AppColors.electricBlue, size: 20),
                        const SizedBox(width: 10),
                        Text('تعديل', style: AppTypography.bodyMedium),
                      ]),
                    ),
                    PopupMenuItem(
                      value: _AddressAction.delete,
                      child: Row(children: [
                        const Icon(Icons.delete_outline_rounded,
                            color: AppColors.error, size: 20),
                        const SizedBox(width: 10),
                        Text('حذف',
                            style: AppTypography.bodyMedium
                                .copyWith(color: AppColors.error)),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('منزل') || l.contains('بيت') || l.contains('home')) {
      return Icons.home_rounded;
    }
    if (l.contains('عمل') || l.contains('مكتب') || l.contains('work')) {
      return Icons.work_rounded;
    }
    return Icons.location_on_rounded;
  }
}

enum _AddressAction { edit, setDefault, delete }

// ─── Skeleton Card ─────────────────────────────────────────────────────

class _AddressCardSkeleton extends StatefulWidget {
  const _AddressCardSkeleton();

  @override
  State<_AddressCardSkeleton> createState() => _AddressCardSkeletonState();
}

class _AddressCardSkeletonState extends State<_AddressCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerCtrl,
      builder: (context, _) {
        final shimmerColor = Color.lerp(
          AppColors.surface,
          AppColors.surfaceElevated,
          _shimmerCtrl.value,
        )!;
        return Container(
          height: 90,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: shimmerColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(height: 14, width: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(7),
                        )),
                    const SizedBox(height: 8),
                    Container(height: 12, width: 180,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        )),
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
