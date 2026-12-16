import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../widgets/common/paginated_stream_list.dart';

/// Orders management: newest sub_orders with cancel / reassign-driver actions.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  static const _statusLabels = {
    'orderReceived': 'تم الاستلام',
    'accepted': 'مقبول',
    'preparing': 'قيد التحضير',
    'readyForPickup': 'جاهز للاستلام',
    'driverAssigned': 'سائق مُعيّن',
    'onTheWayToMerchant': 'السائق في الطريق',
    'atMerchant': 'عند التاجر',
    'pickedUp': 'تم الاستلام',
    'onTheWay': 'في الطريق للعميل',
    'arrived': 'وصل',
    'delivered': 'تم التسليم',
    'cancelled': 'ملغي',
  };

  @override
  Widget build(BuildContext context) {
    return PaginatedStreamList(
      buildStream: (limit) => FirebaseFirestore.instance
          .collection('sub_orders')
          .orderBy('createdAt', descending: true)
          .limit(limit),
      itemBuilder: (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final status = (data['status'] ?? '') as String;
        final driverId = data['driverId'] as String?;
        return ExpansionTile(
          title: Text('#${doc.id.substring(0, doc.id.length.clamp(0, 12))} · ${_statusLabels[status] ?? status}'),
          subtitle: Text(
            '${data['merchantName'] ?? ''} · ${(data['total'] ?? 0).toString()} ل.ج · ${driverId != null ? "سائق مرتبط" : "بدون سائق"}',
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (action) async {
              if (action == 'cancel') {
                await doc.reference.update(
                  {'status': 'cancelled', 'cancelledBy': 'admin', 'updatedAt': FieldValue.serverTimestamp()},
                );
              } else if (action == 'reassign') {
                await doc.reference.update({
                  'status': 'readyForPickup',
                  'driverId': FieldValue.delete(),
                  'rejectedDrivers': FieldValue.arrayUnion([driverId ?? '']),
                  'updatedAt': FieldValue.serverTimestamp(),
                });
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'cancel', child: Text('إلغاء الطلب')),
              PopupMenuItem(value: 'reassign', child: Text('إعادة إسناد لسائق')),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('العميل: ${data['customerName'] ?? '—'}  ·  ${data['customerPhone'] ?? '—'}'),
                  Text('التاجر: ${data['merchantName'] ?? '—'}  ·  المطعم: ${data['restaurantId'] ?? '—'}'),
                  Text('وقت الإنشاء: ${_fmt(data['createdAt'])}  ·  آخر تحديث: ${_fmt(data['updatedAt'])}'),
                  if (data['rejectedDrivers'] is List && (data['rejectedDrivers'] as List).isNotEmpty)
                    Text('سائقون رفضوا: ${(data['rejectedDrivers'] as List).join(', ')}'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _fmt(dynamic ts) {
    final t = ts?.toDate();
    return t == null ? '—' : '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} ${t.hour}:${t.minute.toString().padLeft(2, '0')}';
  }
}
