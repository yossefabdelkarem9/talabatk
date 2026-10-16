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
                _buildActionButtons(status, docId, context, data),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionButtons(String status, String docId, BuildContext context, Map<String, dynamic> orderData) {
    if (status == 'orderReceived') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: () => _updateOrderStatus(docId, orderData['parentOrderId'], 'rejected', orderData),
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () => _updateOrderStatus(docId, orderData['parentOrderId'], 'accepted', orderData),
            child: const Text('Accept'),
          ),
        ],
      );
    } else if (status == 'accepted') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, orderData['parentOrderId'], 'preparing', orderData),
        child: const Text('Prepare'),
      );
    } else if (status == 'preparing') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, orderData['parentOrderId'], 'readyForPickup', orderData),
        child: const Text('Ready for Pickup'),
      );
    }

    return const SizedBox();
  }

  Future<void> _updateOrderStatus(String subOrderId, String? parentOrderId, String newStatus, Map<String, dynamic> orderData) async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    batch.update(firestore.collection('sub_orders').doc(subOrderId), {'status': newStatus});
    
    if (parentOrderId != null) {
      // In a real multi-merchant cart, we'd need to aggregate sub_order statuses. 
      // For now, we sync the parent order status directly to reflect progress.
      batch.update(firestore.collection('orders').doc(parentOrderId), {'status': newStatus});
    }

    await batch.commit();
    if (newStatus == 'readyForPickup') {
      await _triggerDispatchEngine(subOrderId, orderData);
    }
  }

  Future<void> _triggerDispatchEngine(String subOrderId, Map<String, dynamic> orderData) async {
    final docRef = FirebaseFirestore.instance.collection('sub_orders').doc(subOrderId);
    
    // Set status to pending while searching
    await docRef.update({'status': 'readyForPickup'});

    final merchantLat = (orderData['merchantLat'] ?? 0.0).toDouble();
    final merchantLng = (orderData['merchantLng'] ?? 0.0).toDouble();
    final rejectedDrivers = List<String>.from(orderData['rejectedDrivers'] ?? []);

    final driversSnap = await FirebaseFirestore.instance
        .collection('drivers')
        .where('isOnline', isEqualTo: true)
        .get();

    String? bestDriver;
    double bestScore = -999999;

    for (var doc in driversSnap.docs) {
      if (rejectedDrivers.contains(doc.id)) continue;
      
      final d = doc.data();
      final dLat = (d['lat'] ?? 0.0).toDouble();
      final dLng = (d['lng'] ?? 0.0).toDouble();
      final rating = (d['rating'] ?? 5.0).toDouble();
      final workload = (d['activeOrders'] ?? 0).toInt();

      // Euclidean distance proxy
      final distSq = (merchantLat - dLat) * (merchantLat - dLat) + (merchantLng - dLng) * (merchantLng - dLng);
      
      // Score = Rating * 10 - distance * 100 - workload * 20
      final score = (rating * 10) - (distSq * 1000) - (workload * 20);

      if (score > bestScore) {
        bestScore = score;
        bestDriver = doc.id;
      }
    }

    if (bestDriver != null) {
      await docRef.update({
        'notifiedDriverId': bestDriver,
        'status': 'pendingDriverAcceptance',
      });
    } else {
      await docRef.update({'status': 'driverUnavailable'});
    }
  }
}
