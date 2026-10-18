import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Driver delivered history + simple earnings wallet (Unified App port).
class DriverHistoryScreen extends StatefulWidget {
  const DriverHistoryScreen({super.key});

  @override
  State<DriverHistoryScreen> createState() => _DriverHistoryScreenState();
}

class _DriverHistoryScreenState extends State<DriverHistoryScreen> {
  int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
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
    final driverId = FirebaseAuth.instance.currentUser?.uid;
    if (driverId == null) {
      return const Scaffold(body: Center(child: Text('غير مسجل الدخول')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('السجل والمحفظة')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sub_orders')
            .where('driverId', isEqualTo: driverId)
            .where('status', isEqualTo: 'delivered')
            .orderBy('createdAt', descending: true)
            .limit(_limit)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Text('خطأ: ${snapshot.error} \nقد تكون هناك حاجة لفهرس.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
                child: Text('لا توجد تسليمات مكتملة بعد.'));
          }

          // Hardcoded delivery fee 15 EGP for demo purposes
          final totalEarnings = docs.length * 15.0;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: const Color(0xFFFF8A00).withValues(alpha: 0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('إجمالي التسليمات',
                            style: TextStyle(fontSize: 16)),
                        Text('${docs.length}',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('إجمالي الأرباح',
                            style: TextStyle(fontSize: 16)),
                        Text('$totalEarnings ج.م',
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: docs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == docs.length) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: docs.length >= _limit
                              ? const CircularProgressIndicator()
                              : const Text('لا مزيد من التسليمات.'),
                        ),
                      );
                    }
                    final data =
                        docs[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading:
                            const Icon(Icons.check_circle, color: Colors.green),
                        title: Text('طلب: ${docs[index].id}'),
                        subtitle: Text(
                            'العميل: ${data['customerName'] ?? 'غير معروف'}\nالأجرة: 15.0 ج.م'),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
