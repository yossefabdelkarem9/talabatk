import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/presentation/providers/order_provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId, this.initialOrder});

  final String orderId;
  final OrderEntity? initialOrder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text('تفاصيل الطلب', style: AppTypography.titleLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: StreamBuilder<OrderEntity?>(
        initialData: initialOrder,
        stream: context.read<OrderProvider>().watchSingleOrder(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.electricBlue));
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Text(
                'الطلب غير متوفر',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
              ),
            );
          }

          final order = snapshot.data!;
          final formattedDate = intl.DateFormat('dd MMM yyyy, hh:mm a', 'ar').format(order.createdAt);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(order, formattedDate),
                const SizedBox(height: 24),
                _buildTimeline(order.status),
                const SizedBox(height: 24),
                _buildAddress(order.addressText),
                const SizedBox(height: 24),
                if (order.status == OrderStatus.onTheWay || order.status == OrderStatus.pickedUp || order.status == OrderStatus.driverAssigned || order.status == OrderStatus.onTheWayToMerchant || order.status == OrderStatus.atMerchant || order.status == OrderStatus.arrived)
                  _buildLiveTrackingMap(order.id),
                if (order.status == OrderStatus.onTheWay || order.status == OrderStatus.pickedUp || order.status == OrderStatus.driverAssigned || order.status == OrderStatus.onTheWayToMerchant || order.status == OrderStatus.atMerchant || order.status == OrderStatus.arrived)
                  const SizedBox(height: 24),
                _buildItems(order),
                const SizedBox(height: 24),
                _buildSummary(order),
                const SizedBox(height: 32),
                if (order.status == OrderStatus.orderReceived)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => _showCancelDialog(context, order.id),
                      child: Text(
                        'إلغاء الطلب',
                        style: AppTypography.titleMedium.copyWith(color: AppColors.error),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCancelDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('إلغاء الطلب', style: AppTypography.titleLarge),
        content: Text('هل أنت متأكد من إلغاء هذا الطلب؟', style: AppTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('تراجع', style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<OrderProvider>().cancelOrder(id);
            },
            child: Text('إلغاء', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(OrderEntity order, String date) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.receipt_long_rounded, color: AppColors.electricBlue, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.restaurantName, style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text('طلب #${order.id.substring(0, 8).toUpperCase()}', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                Text(date, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(OrderStatus currentStatus) {
    if (currentStatus == OrderStatus.cancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'تم إلغاء هذا الطلب',
          style: AppTypography.titleMedium.copyWith(color: AppColors.error),
          textAlign: TextAlign.center,
        ),
      );
    }

    final steps = [
      OrderStatus.orderReceived,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ];

    int currentIndex = -1;
    switch (currentStatus) {
      case OrderStatus.orderReceived: currentIndex = 0; break;
      case OrderStatus.accepted: currentIndex = 1; break;
      case OrderStatus.preparing: currentIndex = 2; break;
      case OrderStatus.readyForPickup: currentIndex = 2; break;
      case OrderStatus.driverAssigned: currentIndex = 2; break;
      case OrderStatus.onTheWayToMerchant: currentIndex = 2; break;
      case OrderStatus.atMerchant: currentIndex = 2; break;
      case OrderStatus.pickedUp: currentIndex = 2; break;
      case OrderStatus.onTheWay: currentIndex = 3; break;
      case OrderStatus.arrived: currentIndex = 3; break;
      case OrderStatus.delivered: currentIndex = 4; break;
      default: currentIndex = -1; break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('حالة الطلب', style: AppTypography.titleLarge),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: List.generate(steps.length, (index) {
              final step = steps[index];
              final isCompleted = index <= currentIndex;
              final isLast = index == steps.length - 1;

              return IntrinsicHeight(
                child: Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted ? AppColors.electricBlue : AppColors.background,
                            border: Border.all(
                              color: isCompleted ? AppColors.electricBlue : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check, size: 14, color: AppColors.surface)
                              : null,
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: isCompleted ? AppColors.electricBlue : AppColors.border,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24.0),
                        child: Text(
                          step.nameAr,
                          style: AppTypography.titleMedium.copyWith(
                            color: isCompleted ? AppColors.textPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildAddress(String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('التوصيل إلى', style: AppTypography.titleLarge),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.electricBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  address,
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItems(OrderEntity order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('العناصر', style: AppTypography.titleLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: order.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          '${item.quantity}x',
                          style: AppTypography.caption.copyWith(color: AppColors.electricBlue, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.name, style: AppTypography.bodyMedium),
                    ),
                    Text('${item.totalPrice.toStringAsFixed(2)} ج.م', style: AppTypography.titleMedium),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(OrderEntity order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ملخص الطلب', style: AppTypography.titleLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _SummaryRow(label: 'المجموع الفرعي', value: '${order.subtotal.toStringAsFixed(2)} ج.م'),
              const SizedBox(height: 12),
              _SummaryRow(label: 'رسوم التوصيل', value: '${order.deliveryFee.toStringAsFixed(2)} ج.م'),
              if (order.taxes > 0) ...[
                const SizedBox(height: 12),
                _SummaryRow(label: 'الضرائب', value: '${order.taxes.toStringAsFixed(2)} ج.م'),
              ],
              const Divider(color: AppColors.border, height: 32),
              _SummaryRow(
                label: 'الإجمالي',
                value: '${order.total.toStringAsFixed(2)} ج.م',
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLiveTrackingMap(String parentOrderId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('sub_orders').where('parentOrderId', isEqualTo: parentOrderId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox.shrink();
        final subOrderData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
        final driverId = subOrderData['driverId'] as String?;
        final customerLat = (subOrderData['customerLat'] ?? 30.0).toDouble();
        final customerLng = (subOrderData['customerLng'] ?? 31.0).toDouble();

        if (driverId == null) return const SizedBox.shrink();

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('drivers').doc(driverId).snapshots(),
          builder: (context, driverSnap) {
            if (!driverSnap.hasData || !driverSnap.data!.exists) return const SizedBox.shrink();
            final driverData = driverSnap.data!.data() as Map<String, dynamic>;
            final driverLat = (driverData['lat'] ?? customerLat).toDouble();
            final driverLng = (driverData['lng'] ?? customerLng).toDouble();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('التتبع المباشر', style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(driverLat, driverLng),
                        initialZoom: 14.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.talabatak.customer',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(customerLat, customerLng),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.home, color: Colors.blue, size: 40),
                            ),
                            Marker(
                              point: LatLng(driverLat, driverLng),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.directions_car, color: Colors.green, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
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
