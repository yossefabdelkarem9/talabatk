import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../widgets/common/paginated_stream_list.dart';

/// Drivers management: online/active status + suspend toggle.
class DriversTab extends StatelessWidget {
  const DriversTab({super.key});

  @override
  Widget build(BuildContext context) {
    return PaginatedStreamList(
      buildStream: (limit) =>
          FirebaseFirestore.instance.collection('drivers').limit(limit),
      itemBuilder: (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final isActive = data['isActive'] ?? true;
        final isOnline = data['isOnline'] ?? false;
        final activeOrders = data['activeOrders'] ?? 0;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isOnline ? Colors.green : Colors.grey,
            child: const Icon(Icons.directions_car, color: Colors.white),
          ),
          title: Text(data['name'] ?? doc.id),
          subtitle: Text(
            '$activeOrders طلب نشط · ${isOnline ? "أونلاين" : "أوفلاين"} · ${isActive ? "مسموح" : "موقوف"}',
          ),
          trailing: Switch(
            value: isActive,
            onChanged: (val) => doc.reference
                .update({'isActive': val, 'updatedAt': FieldValue.serverTimestamp()}),
          ),
        );
      },
    );
  }
}
