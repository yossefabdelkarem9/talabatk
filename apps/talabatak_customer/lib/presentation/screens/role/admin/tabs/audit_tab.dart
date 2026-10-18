import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../widgets/common/paginated_stream_list.dart';

/// Audit logs: every sensitive write recorded by the backend/scripts/rules
/// helpers (readable by admins only per firestore.rules).
class AuditTab extends StatelessWidget {
  const AuditTab({super.key});

  @override
  Widget build(BuildContext context) {
    return PaginatedStreamList(
      buildStream: (limit) => FirebaseFirestore.instance
          .collection('audit_logs')
          .orderBy('createdAt', descending: true)
          .limit(limit),
      itemBuilder: (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final action = data['action'] ?? '—';
        final actor = data['actorUid'] ?? '—';
        return ListTile(
          leading: const Icon(Icons.receipt_long, color: Colors.indigo),
          title: Text('$action'),
          subtitle: Text(
            'بواسطة: $actor · target: ${data['target'] ?? doc.id} · ${data['createdAt']?.toDate().toString().substring(0, 16) ?? '—'}',
          ),
        );
      },
    );
  }
}
