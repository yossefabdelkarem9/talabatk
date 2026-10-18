import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MetricsTab extends StatelessWidget {
  const MetricsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard Metrics', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildMetricCard('Active Orders', FirebaseFirestore.instance.collection('sub_orders').where('status', whereIn: ['orderReceived', 'accepted', 'preparing', 'readyForPickup', 'driverAssigned', 'onTheWayToMerchant', 'atMerchant', 'pickedUp', 'onTheWay', 'arrived']).count()),
                _buildMetricCard('Completed Orders', FirebaseFirestore.instance.collection('sub_orders').where('status', isEqualTo: 'delivered').count()),
                _buildRevenueCard(),
                _buildMetricCard('Online Drivers', FirebaseFirestore.instance.collection('drivers').where('isOnline', isEqualTo: true).count()),
                _buildMetricCard('Total Merchants', FirebaseFirestore.instance.collection('merchants').count()),
                _buildMetricCard('Total Customers', FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'customer').count()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, AggregateQuery query) {
    return Card(
      elevation: 2,
      child: FutureBuilder<AggregateQuerySnapshot>(
        future: query.get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final count = snapshot.data?.count ?? 0;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 8),
              Text('$count', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.indigo)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Card(
      elevation: 2,
      child: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance.collection('sub_orders').where('status', isEqualTo: 'delivered').limit(500).get(),
        builder: (ctx, snap) {
           if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
           double revenue = 0;
           if (snap.hasData) {
             for (var doc in snap.data!.docs) {
               revenue += (doc.data() as Map<String, dynamic>)['total'] ?? 0.0;
             }
           }
           return Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               const Text('Total Revenue', style: TextStyle(fontSize: 18, color: Colors.grey)),
               const SizedBox(height: 8),
               Text('${revenue.toStringAsFixed(2)} EGP', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
             ],
           );
        }
      ),
    );
  }
}
