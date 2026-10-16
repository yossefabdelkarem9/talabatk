import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/merchant_auth_provider.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final merchantId = context.watch<MerchantAuthProvider>().merchantProfile?.id;
    if (merchantId == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sub_orders')
          .where('merchantId', isEqualTo: merchantId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        int pending = 0, preparing = 0, completed = 0;
        double todayRevenue = 0.0;

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status'];
          final total = (data['total'] ?? 0.0).toDouble();

          if (status == 'orderReceived' || status == 'accepted') pending++;
          if (status == 'preparing') preparing++;
          if (status == 'delivered') {
            completed++;
            todayRevenue += total; // Simplified for "today"
          }
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatCard(title: 'Revenue Today', value: '$todayRevenue EGP', color: Colors.green),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _StatCard(title: 'Pending', value: pending.toString(), color: Colors.orange)),
                  const SizedBox(width: 16),
                  Expanded(child: _StatCard(title: 'Preparing', value: preparing.toString(), color: Colors.blue)),
                ],
              ),
              const SizedBox(height: 16),
              _StatCard(title: 'Completed Orders', value: completed.toString(), color: Colors.purple),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
