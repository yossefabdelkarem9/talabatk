import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Driver orders module (Unified App — ported from talabatak_driver).
///
/// • Queue: watches `sub_orders` with status `readyForPickup` — the claim is
///   an atomic client transaction (Spark bridge until Functions/Blaze).
/// • Active deliveries: driver-scoped stream with staged status buttons.
/// • GPS: writes live position + availability into `drivers/{uid}` (U3 the
///   customer's order screen reads the same doc for the live marker).
class DriverOrdersScreen extends StatefulWidget {
  const DriverOrdersScreen({super.key});

  @override
  State<DriverOrdersScreen> createState() => _DriverOrdersScreenState();
}

class _DriverOrdersScreenState extends State<DriverOrdersScreen> {
  StreamSubscription<Position>? _positionStream;
  String? _currentPopupOrderId;

  String get _driverId => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  /// ── Live GPS → drivers/{uid} (lat/lng/isOnline/isAvailable) ──
  Future<void> _startLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
    }

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        timeLimit: Duration(seconds: 30),
      ),
    ).listen((Position position) {
      // set+merge keeps the doc alive even before U4 seeds it.
      FirebaseFirestore.instance.collection('drivers').doc(_driverId).set({
        'lat': position.latitude,
        'lng': position.longitude,
        'lastUpdated': FieldValue.serverTimestamp(),
        'isOnline': true,
        'isAvailable': true,
      }, SetOptions(merge: true));
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _signOut() async {
    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(_driverId)
        .set({'isOnline': false, 'isAvailable': false}, SetOptions(merge: true));
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final driverId = _driverId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('قسم السائق'),
        actions: [
          IconButton(
            tooltip: 'السجل والمحفظة',
            icon: const Icon(Icons.history),
            onPressed: () => context.go('/driver/history'),
          ),
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── BRIDGE queue (Spark): readyForPickup pool + atomic claim ──
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('sub_orders')
                .where('status', isEqualTo: 'readyForPickup')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();

              final offers = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final rejected = List<String>.from(data['rejectedDrivers'] ?? []);
                return (data['driverId'] == null) &&
                    (data['notifiedDriverId'] == null ||
                        data['notifiedDriverId'] == driverId) &&
                    !rejected.contains(driverId);
              }).toList();

              WidgetsBinding.instance.addPostFrameCallback((_) {
                _checkAndShowIncomingOrder(offers, context, driverId);
              });

              if (offers.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active,
                        color: Color(0xFFFF8A00)),
                    title: Text(
                        'طلب جديد #${offers.first.id.substring(0, 8).toUpperCase()}'),
                    subtitle: Text(
                        'المحل: ${offers.first['merchantName'] ?? ''}\nاضغط "قبول" لاستلام الطلب'),
                  ),
                ),
              );
            },
          ),
          // ── My active deliveries ──
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('sub_orders')
                  .where('driverId', isEqualTo: driverId)
                  .where('status', whereIn: [
                'driverAssigned',
                'onTheWayToMerchant',
                'atMerchant',
                'pickedUp',
                'onTheWay',
                'arrived',
              ]).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final myOrders = snapshot.data!.docs;
                if (myOrders.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات نشطة الآن…'));
                }

                return ListView.builder(
                  itemCount: myOrders.length,
                  itemBuilder: (context, index) {
                    final data = myOrders[index].data() as Map<String, dynamic>;
                    final status = data['status'] as String;
                    final docId = myOrders[index].id;

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            ListTile(
                              title: Text('طلب: $docId'),
                              subtitle: Text(
                                  'الحالة: ${_statusAr(status)}\nالمحل: ${data['merchantName'] ?? ''}'),
                              trailing: _buildPrimaryActionButton(
                                  status, docId, data['parentOrderId'] as String?),
                            ),
                            _buildSmartDeliveryCard(data),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Incoming offer popup ──────────────────────────────────────────

  void _checkAndShowIncomingOrder(
      List<QueryDocumentSnapshot> docs, BuildContext context, String driverId) {
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['status'] == 'readyForPickup') {
        if (_currentPopupOrderId != doc.id) {
          _currentPopupOrderId = doc.id;
          _showIncomingOrderPopup(context, doc.id, data, driverId);
        }
      }
    }
  }

  void _showIncomingOrderPopup(BuildContext context, String docId,
      Map<String, dynamic> data, String driverId) {
    final parentOrderId = data['parentOrderId'] as String?;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('طلب جديد!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('المحل: ${data['merchantName'] ?? ''}'),
            Text('عنوان العميل: ${data['addressText'] ?? ''}'),
            const SizedBox(height: 16),
            const Text('أرباح متوقعة: 15 ج.م'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _rejectOrder(docId, driverId);
            },
            child: const Text('رفض', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _acceptOrder(docId, driverId, parentOrderId);
            },
            child: const Text('قبول'),
          ),
        ],
      ),
    );
  }

  // ─── Accept (atomic transaction) ───────────────────────────────────

  Future<void> _acceptOrder(
      String docId, String driverId, String? parentOrderId) async {
    _currentPopupOrderId = null;
    final docRef = FirebaseFirestore.instance.collection('sub_orders').doc(docId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) throw Exception('الطلب غير موجود!');
        final status = snapshot.get('status');
        if (status != 'readyForPickup') throw Exception('تم استلام الطلب بالفعل!');

        transaction.update(docRef, {
          'status': 'driverAssigned',
          'driverId': driverId,
          'driverName': FirebaseAuth.instance.currentUser?.displayName ?? '',
          'notifiedDriverId': FieldValue.delete(),
        });

        // set+merge: driver doc may not exist yet (U4 seeds it, but never crash).
        transaction.set(
            FirebaseFirestore.instance.collection('drivers').doc(driverId),
            {'activeOrders': FieldValue.increment(1), 'isAvailable': false},
            SetOptions(merge: true));

        if (parentOrderId != null) {
          transaction.update(
              FirebaseFirestore.instance.collection('orders').doc(parentOrderId),
              {'status': 'driverAssigned', 'driverIds': FieldValue.arrayUnion([driverId])});
        }
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم استلام الطلب ✓')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('فشل: $e')));
    }
  }

  // ─── Reject + smart fallback dispatch ──────────────────────────────

  Future<void> _rejectOrder(String docId, String driverId) async {
    _currentPopupOrderId = null;
    final docRef = FirebaseFirestore.instance.collection('sub_orders').doc(docId);

    await docRef.update({
      'rejectedDrivers': FieldValue.arrayUnion([driverId]),
      'notifiedDriverId': FieldValue.delete(),
    });

    final driversSnap = await FirebaseFirestore.instance
        .collection('drivers')
        .where('isOnline', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .get();

    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم رفض الطلب.')));
      return;
    }

    final data = docSnap.data()!;
    final rejectedDrivers = List<String>.from(data['rejectedDrivers'] ?? []);
    final merchantLat = (data['merchantLat'] ?? 0.0).toDouble();
    final merchantLng = (data['merchantLng'] ?? 0.0).toDouble();

    String? bestDriver;
    double bestScore = -999999;

    for (var doc in driversSnap.docs) {
      if (rejectedDrivers.contains(doc.id)) continue;
      if (doc.id == driverId) continue;

      final d = doc.data();
      final dLat = (d['lat'] ?? 0.0).toDouble();
      final dLng = (d['lng'] ?? 0.0).toDouble();
      final rating = (d['rating'] ?? 5.0).toDouble();
      final workload = (d['activeOrders'] ?? 0).toInt();

      final distSq = (merchantLat - dLat) * (merchantLat - dLat) +
          (merchantLng - dLng) * (merchantLng - dLng);
      final score = (rating * 10) - (distSq * 1000) - (workload * 20);

      if (score > bestScore) {
        bestScore = score;
        bestDriver = doc.id;
      }
    }

    if (bestDriver != null) {
      await docRef.update({'notifiedDriverId': bestDriver});
    } else {
      await docRef.update({'status': 'driverUnavailable'});
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم رفض الطلب.')));
  }

  // ─── Staged status actions ─────────────────────────────────────────

  Widget _buildPrimaryActionButton(
      String status, String docId, String? parentOrderId) {
    if (status == 'driverAssigned') {
      return ElevatedButton(
        onPressed: () =>
            _updateOrderStatus(docId, parentOrderId, 'onTheWayToMerchant'),
        child: const Text('في الطريق للمحل'),
      );
    } else if (status == 'onTheWayToMerchant') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'atMerchant'),
        child: const Text('وصلت للمحل'),
      );
    } else if (status == 'atMerchant') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'pickedUp'),
        child: const Text('استلمت الطلب'),
      );
    } else if (status == 'pickedUp') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'onTheWay'),
        child: const Text('في الطريق للعميل'),
      );
    } else if (status == 'onTheWay') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'arrived'),
        child: const Text('وصلت للعميل'),
      );
    } else if (status == 'arrived') {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        onPressed: () => _updateOrderStatus(docId, parentOrderId, 'delivered'),
        icon: const Icon(Icons.check, size: 18),
        label: const Text('تم التسليم'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSmartDeliveryCard(Map<String, dynamic> data) {
    final customerPhone = (data['customerPhone'] ?? '').toString();
    final lat = data['customerLat'] ?? 0.0;
    final lng = data['customerLng'] ?? 0.0;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.blue),
            onPressed: () => _launchUrl('tel:$customerPhone'),
            tooltip: 'اتصال بالعميل',
          ),
          IconButton(
            icon: const Icon(Icons.chat, color: Colors.green),
            onPressed: () => _launchUrl('https://wa.me/$customerPhone'),
            tooltip: 'واتساب العميل',
          ),
          IconButton(
            icon: const Icon(Icons.navigation, color: Colors.redAccent),
            onPressed: () => _launchUrl(
                'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
            tooltip: 'مسار التنقل',
          ),
        ],
      ),
    );
  }

  /// Status mirror into both sub_order and parent order (batch).
  Future<void> _updateOrderStatus(
      String subOrderId, String? parentOrderId, String newStatus) async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    batch.update(firestore.collection('sub_orders').doc(subOrderId),
        {'status': newStatus, 'updatedAt': FieldValue.serverTimestamp()});

    if (parentOrderId != null) {
      batch.update(firestore.collection('orders').doc(parentOrderId),
          {'status': newStatus, 'updatedAt': FieldValue.serverTimestamp()});
    }

    if (newStatus == 'delivered') {
      batch.update(firestore.collection('drivers').doc(_driverId), {
        'activeOrders': FieldValue.increment(-1),
        'isAvailable': true,
      });
    }

    await batch.commit();
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('لا يمكن فتح الرابط: $urlString')));
      }
    }
  }

  String _statusAr(String status) => switch (status) {
        'driverAssigned' => 'تم التعيين',
        'onTheWayToMerchant' => 'في الطريق للمحل',
        'atMerchant' => 'وصل المحل',
        'pickedUp' => 'تم الاستلام',
        'onTheWay' => 'في الطريق للعميل',
        'arrived' => 'وصل العميل',
        'delivered' => 'تم التسليم',
        _ => status,
      };
}
