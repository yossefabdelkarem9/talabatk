import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../widgets/common/paginated_stream_list.dart';

/// Merchants management: list + suspend/activate toggle.
class MerchantsTab extends StatelessWidget {
  const MerchantsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return PaginatedStreamList(
      buildStream: (limit) =>
          FirebaseFirestore.instance.collection('merchants').limit(limit),
      itemBuilder: (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final isActive = data['isActive'] ?? true;
        return ListTile(
          leading: CircleAvatar(
            child: Text((data['storeName'] as String?)?.isNotEmpty == true
                ? data['storeName'][0]
                : '؟'),
          ),
          title: Text(data['storeName'] ?? data['email'] ?? doc.id),
          subtitle: Text('${data['email'] ?? ''} · ${isActive ? "نشط" : "موقوف"}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: isActive,
                onChanged: (val) => doc.reference
                    .update({'isActive': val, 'updatedAt': FieldValue.serverTimestamp()}),
              ),
            ],
          ),
        );
      },
    );
  }
}
