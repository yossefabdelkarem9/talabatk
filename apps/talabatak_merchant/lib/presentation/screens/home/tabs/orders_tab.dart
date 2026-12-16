import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/merchant_auth_provider.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        setState(() {
          _limit += 20;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final merchantId = context.watch<MerchantAuthProvider>().merchantProfile?.id;
    if (merchantId == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sub_orders')
          .where('merchantId', isEqualTo: merchantId)
          .orderBy('createdAt', descending: true)
          .limit(_limit)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        final activeDocs = docs.where((d) {
          final s = d['status'] as String;
          return s != 'delivered' && s != 'cancelled' && s != 'rejected';
        }).toList();

        final pastDocs = docs.where((d) {
          final s = d['status'] as String;
          return s == 'delivered' || s == 'cancelled' || s == 'rejected';
        }).toList();

        return ListView(
          controller: _scrollController,
          children: [
            if (activeDocs.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Active Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...activeDocs.map((doc) => _buildOrderCard(doc, context)),
            ],
            if (pastDocs.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Order History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...pastDocs.map((doc) => _buildOrderCard(doc, context)),
            ],
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: docs.length >= _limit 
                  ? const CircularProgressIndicator() 
                  : const Text('No more orders.'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderCard(QueryDocumentSnapshot doc, BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final status = data['status'] as String;
    final total = data['total'];
    final docId = doc.id;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Text('Order: $docId'),
        subtitle: Text('Status: $status | Total: $total EGP'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Customer: ${data['customerName'] ?? 'Unknown'}'),
                Text('Address: ${data['addressText'] ?? 'Unknown'}'),
                const SizedBox(height: 16),
                _buildActionButtons(status, docId, context, data['parentOrderId'] as String?),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionButtons(String status, String docId, BuildContext context, String? parentOrderId) {
    if (status == 'orderReceived') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: () => _updateOrderStatus(docId, parentOrderId, 'rejected'),
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () => _updateOrderStatus(docId, parentOrderId, 'accepted'),
            child: const Text('Accept'),
          ),
        ],
      );
    } else if (status == 'accepted') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'preparing'),
        child: const Text('Prepare'),
      );
    } else if (status == 'preparing') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'readyForPickup'),
        child: const Text('Ready for Pickup'),
      );
    }

    return const SizedBox();
  }

  Future<void> _updateOrderStatus(String subOrderId, String? parentOrderId, String newStatus) async {
    // Parent order status is aggregated server-side (Phase 6 functions);
    // the customer app already streams sub_orders directly.
    await FirebaseFirestore.instance
        .collection('sub_orders')
        .doc(subOrderId)
        .update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // readyForPickup is picked up by the driver queue stream — no client-side
    // dispatch anymore (Phase 6 functions will send targeted FCM pings).
  }
}
