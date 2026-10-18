import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'merchant_catalog_screen.dart';

/// Merchant module (Unified App — ported from talabatak_merchant).
///
/// Resolves the merchant restaurant doc via `restaurants` where
/// `ownerUid == uid` (same rule RoleResolver uses), then offers:
/// Dashboard stats / incoming orders / catalog in a BottomNav.
class MerchantHubScreen extends StatefulWidget {
  const MerchantHubScreen({super.key});

  @override
  State<MerchantHubScreen> createState() => _MerchantHubScreenState();
}

class _MerchantHubScreenState extends State<MerchantHubScreen> {
  int _currentIndex = 0;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> _toggleOpen(bool val, String merchantId) async {
    // Keep merchants/{id} and the storefront restaurants/{id} in sync.
    await FirebaseFirestore.instance
        .collection('merchants')
        .doc(merchantId)
        .update({'isOpen': val});
    await FirebaseFirestore.instance
        .collection('restaurants')
        .doc(merchantId)
        .update({'isOpen': val});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قسم التاجر'),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: FirebaseAuth.instance.signOut,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Live ownership stream from merchants/{docId} (ownerUid rule);
        // the storefront lives at restaurants/{docId}.
        stream: FirebaseFirestore.instance
            .collection('merchants')
            .where('ownerUid', isEqualTo: _uid)
            .limit(1)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا يوجد محل مرتبط بحسابك.\n'
                  'اطلب من الإدارة ربط المحل بمالكك (ownerUid).',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final merchantDoc = docs.first;
          final merchantId = merchantDoc.id;
          final merchantData = merchantDoc.data() as Map<String, dynamic>;
          final storeName = merchantData['storeName'] ??
              merchantData['name'] ??
              'متجري';
          final isOpen = merchantData['isOpen'] as bool? ?? true;
          final isApproved = merchantData['isApproved'] as bool? ?? false;

          return Column(
            children: [
              // ── Store header + open switch ──
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFFF8A00).withValues(alpha: .15),
                  child: const Icon(Icons.storefront,
                      color: Color(0xFFFF8A00)),
                ),
                title: Text(storeName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(isApproved
                    ? ' المحل معتمد — تحكم في استقبال الطلبات'
                    : ' بانتظار اعتماد الإدارة'),
                trailing: Switch(
                  value: isOpen,
                  onChanged: (val) => _toggleOpen(val, merchantId),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: [
                    _DashboardTab(merchantId: merchantId),
                    _MerchantOrdersTab(merchantId: merchantId),
                    MerchantCatalogScreen(merchantId: merchantId, uid: _uid),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'المؤشرات'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'الطلبات'),
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'المنتجات'),
        ],
      ),
    );
  }
}

// ─── Dashboard ───────────────────────────────────────────────────────

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.merchantId});
  final String merchantId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sub_orders')
          .where('merchantId', isEqualTo: merchantId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatCard(
                  title: 'إيرادات اليوم',
                  value: '$todayRevenue ج.م',
                  color: Colors.green),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          title: 'قيد الانتظار',
                          value: pending.toString(),
                          color: Colors.orange)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: _StatCard(
                          title: 'قيد التحضير',
                          value: preparing.toString(),
                          color: Colors.blue)),
                ],
              ),
              const SizedBox(height: 16),
              _StatCard(
                  title: 'الطلبات المكتملة',
                  value: completed.toString(),
                  color: Colors.purple),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.title, required this.value, required this.color});
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(title,
                style:
                    TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

// ─── Orders ──────────────────────────────────────────────────────────

class _MerchantOrdersTab extends StatefulWidget {
  const _MerchantOrdersTab({required this.merchantId});
  final String merchantId;

  @override
  State<_MerchantOrdersTab> createState() => _MerchantOrdersTabState();
}

class _MerchantOrdersTabState extends State<_MerchantOrdersTab> {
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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('sub_orders')
          .where('merchantId', isEqualTo: widget.merchantId)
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
        final activeDocs = docs.where((d) {
          final s = d['status'] as String;
          return s != 'delivered' && s != 'cancelled' && s != 'rejected';
        }).toList();

        final pastDocs = docs.where((d) {
          final s = d['status'] as String;
          return s == 'delivered' || s == 'cancelled' || s == 'rejected';
        }).toList();

        if (docs.isEmpty) return const Center(child: Text('لا طلبات بعد.'));

        return ListView(
          controller: _scrollController,
          children: [
            if (activeDocs.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('الطلبات النشطة',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...activeDocs.map((doc) => _buildOrderCard(doc, context)),
            ],
            if (pastDocs.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('سجل الطلبات',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...pastDocs.map((doc) => _buildOrderCard(doc, context)),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: docs.length >= _limit
                    ? const CircularProgressIndicator()
                    : const Text('لا مزيد من الطلبات.'),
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
        title: Text('طلب: $docId'),
        subtitle: Text('الحالة: ${_statusAr(status)} | الإجمالي: $total ج.م'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('العميل: ${data['customerName'] ?? 'غير معروف'}'),
                Text('العنوان: ${data['addressText'] ?? 'غير معروف'}'),
                const SizedBox(height: 16),
                _buildActionButtons(
                    status, docId, context, data['parentOrderId'] as String?),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      String status, String docId, BuildContext context, String? parentOrderId) {
    if (status == 'orderReceived') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: () =>
                _updateOrderStatus(docId, parentOrderId, 'rejected'),
            child: const Text('رفض', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () => _updateOrderStatus(docId, parentOrderId, 'accepted'),
            child: const Text('قبول'),
          ),
        ],
      );
    } else if (status == 'accepted') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'preparing'),
        child: const Text('بدء التحضير'),
      );
    } else if (status == 'preparing') {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        onPressed: () =>
            _updateOrderStatus(docId, parentOrderId, 'readyForPickup'),
        icon: const Icon(Icons.outbound, size: 18),
        label: const Text('جاهز للاستلام'),
      );
    }

    return const SizedBox();
  }

  Future<void> _updateOrderStatus(
      String subOrderId, String? parentOrderId, String newStatus) async {
    // readyForPickup is picked up by the driver queue stream — no client-side
    // dispatch anymore (Functions dispatch arrives with Blaze).
    await FirebaseFirestore.instance
        .collection('sub_orders')
        .doc(subOrderId)
        .update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

String _statusAr(String status) => switch (status) {
      'orderReceived' => 'طلب وارد',
      'accepted' => 'مقبول',
      'preparing' => 'قيد التحضير',
      'readyForPickup' => 'جاهز للاستلام',
      'delivered' => 'تم التسليم',
      'cancelled' => 'ملغي',
      'rejected' => 'مرفوض',
      _ => status,
    };
