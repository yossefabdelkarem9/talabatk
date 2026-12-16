import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/order_provider.dart';
import 'package:talabatak_customer/presentation/providers/order_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/empty_state.dart';
import 'package:talabatak_customer/presentation/widgets/common/error_state.dart';
import 'package:talabatak_customer/presentation/widgets/order/order_skeleton.dart';
import 'package:intl/intl.dart' as intl;

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.isNested = false});

  final bool isNested;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        setState(() {
          _limit += 20;
        });
        _loadOrders();
      }
    });
  }

  void _loadOrders() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<OrderProvider>().watchUserOrders(user.uid, limit: _limit);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.isNested ? null : AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text('طلباتي', style: AppTypography.titleLarge),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          final state = provider.state;
          if (state is OrderLoading && _limit <= 20) {
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (_, _) => const OrderSkeleton(),
            );
          }
          if (state is OrderError) {
            return ErrorState(
              message: state.failure.message,
              onRetry: () {
                final user = context.read<AuthProvider>().currentUser;
                if (user != null) {
                  context.read<OrderProvider>().watchUserOrders(user.uid);
                }
              },
            );
          }
          if (state is OrderLoaded) {
            if (state.orders.isEmpty) {
              return EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'لا توجد طلبات سابقة',
                message: 'قم بإجراء طلبك الأول الآن!',
                actionLabel: 'تصفح المطاعم',
                onAction: () => context.go(RouteConstants.home),
              );
            }
            return _buildOrdersList(state.orders);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOrdersList(List<OrderEntity> orders) {
    // Separate into active and past
    final activeOrders = orders.where((o) => o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled).toList();
    final pastOrders = orders.where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled).toList();

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        if (activeOrders.isNotEmpty) ...[
          Text('الطلبات الحالية', style: AppTypography.titleLarge),
          const SizedBox(height: 16),
          ...activeOrders.map((order) => _OrderCard(order: order)),
          const SizedBox(height: 24),
        ],
        if (pastOrders.isNotEmpty) ...[
          Text('الطلبات السابقة', style: AppTypography.titleLarge),
          const SizedBox(height: 16),
          ...pastOrders.map((order) => _OrderCard(order: order)),
        ],
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: orders.length >= _limit 
              ? const CircularProgressIndicator() 
              : const Text('No more orders.'),
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderEntity order;

  Color _getStatusColor() {
    switch (order.status) {
      case OrderStatus.orderReceived:
        return Colors.orange;
      case OrderStatus.accepted:
      case OrderStatus.preparing:
      case OrderStatus.readyForPickup:
      case OrderStatus.driverAssigned:
      case OrderStatus.onTheWayToMerchant:
      case OrderStatus.atMerchant:
      case OrderStatus.pickedUp:
        return Colors.blue;
      case OrderStatus.onTheWay:
      case OrderStatus.arrived:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
      case OrderStatus.driverUnavailable:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = intl.DateFormat('dd MMM yyyy, hh:mm a', 'ar').format(order.createdAt);

    return GestureDetector(
      onTap: () {
        context.push(RouteConstants.orderDetails.replaceAll(':id', order.id), extra: order);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.restaurantName,
                    style: AppTypography.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getStatusColor().withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    order.status.nameAr,
                    style: AppTypography.caption.copyWith(color: _getStatusColor(), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'رقم الطلب: #${order.id.substring(0, 8).toUpperCase()}',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              formattedDate,
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const Divider(color: AppColors.border, height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} عناصر',
                  style: AppTypography.bodyMedium,
                ),
                Text(
                  '${order.total.toStringAsFixed(2)} ج.م',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.electricBlue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
