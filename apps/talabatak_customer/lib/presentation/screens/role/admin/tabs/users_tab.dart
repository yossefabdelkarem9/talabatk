import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../widgets/common/paginated_stream_list.dart';

/// Customers management: list + ban/unban.
class UsersTab extends StatelessWidget {
  const UsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return PaginatedStreamList(
      buildStream: (limit) => FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'customer')
          .limit(limit),
      itemBuilder: (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final isBanned = data['isBanned'] ?? false;
        return ListTile(
          leading: CircleAvatar(
            child: Text(
              ((data['name'] as String?)?.isNotEmpty == true ? data['name'][0] : '؟'),
            ),
          ),
          title: Text(data['name'] ?? data['email'] ?? doc.id),
          subtitle: Text('${data['phone'] ?? data['email'] ?? ''} · ${isBanned ? "محظور" : "نشط"}'),
          trailing: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isBanned ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => doc.reference
                .update({'isBanned': !isBanned, 'updatedAt': FieldValue.serverTimestamp()}),
            child: Text(isBanned ? 'إلغاء الحظر' : 'حظر'),
          ),
        );
      },
    );
  }
}
