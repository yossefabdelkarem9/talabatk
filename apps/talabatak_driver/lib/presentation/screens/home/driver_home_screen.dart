import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/driver_auth_provider.dart';
import 'driver_history_screen.dart';
import '../../../core/services/background_listener_service.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  StreamSubscription<Position>? _positionStream;
  String? _currentPopupOrderId;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  void _startLocationTracking() async {
    final driverId = context.read<DriverAuthProvider>().user?.uid;
    if (driverId == null) return;

    BackgroundListenerService.startListening(driverId);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        timeLimit: Duration(seconds: 30),
      ),
    ).listen((Position position) {
      FirebaseFirestore.instance.collection('drivers').doc(driverId).set({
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<DriverAuthProvider>();
    final driverId = auth.user?.uid;

    if (driverId == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverHistoryScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sub_orders')
            .where('status', whereIn: [
              'readyForPickup',
              'driverAssigned',
              'onTheWayToMerchant',
              'atMerchant',
              'pickedUp',
              'onTheWay',
              'arrived'
            ])
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final allDocs = snapshot.data!.docs;
          
          // Show popup logic
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _checkAndShowIncomingOrder(allDocs, driverId, context);
          });

          // Show only my assigned orders
          final myOrders = allDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['driverId'] == driverId;
          }).toList();

          if (myOrders.isEmpty) return const Center(child: Text('Waiting for orders...'));

          return ListView.builder(
            itemCount: myOrders.length,
            itemBuilder: (context, index) {
              final data = myOrders[index].data() as Map<String, dynamic>;
              final status = data['status'] as String;
              final docId = myOrders[index].id;

              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text('Order: $docId'),
                        subtitle: Text('Status: $status\nMerchant: ${data['merchantName']}'),
                        trailing: _buildPrimaryActionButton(status, docId, data),
                      ),
                      if (status == 'driverAssigned' || status == 'onTheWayToMerchant' || status == 'atMerchant' || status == 'pickedUp' || status == 'onTheWay' || status == 'arrived')
                        _buildSmartDeliveryCard(data),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _checkAndShowIncomingOrder(List<QueryDocumentSnapshot> docs, String driverId, BuildContext context) {
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['status'] == 'readyForPickup' && data['notifiedDriverId'] == driverId) {
        if (_currentPopupOrderId != doc.id) {
          _currentPopupOrderId = doc.id;
          _showIncomingOrderPopup(context, doc.id, data, driverId);
        }
      }
    }
  }

  void _showIncomingOrderPopup(BuildContext context, String docId, Map<String, dynamic> data, String driverId) {
    final parentOrderId = data['parentOrderId'] as String?;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('New Order!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Merchant: ${data['merchantName']}'),
            Text('Customer Address: ${data['addressText']}'),
            const SizedBox(height: 16),
            const Text('Expected earnings: 15 EGP'), // Hardcoded for test
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _rejectOrder(docId, driverId);
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _acceptOrder(docId, driverId, parentOrderId);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptOrder(String docId, String driverId, String? parentOrderId) async {
    _currentPopupOrderId = null;
    final docRef = FirebaseFirestore.instance.collection('sub_orders').doc(docId);
    
    // Use Firestore Transaction to prevent race conditions
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) throw Exception('Order does not exist!');
        final status = snapshot.get('status');
        if (status != 'readyForPickup') throw Exception('Order already taken!');

        transaction.update(docRef, {
          'status': 'driverAssigned',
          'driverId': driverId,
          'notifiedDriverId': FieldValue.delete(),
        });

        transaction.update(
            FirebaseFirestore.instance.collection('drivers').doc(driverId),
            {'activeOrders': FieldValue.increment(1), 'isAvailable': false});

        if (parentOrderId != null) {
          transaction.update(FirebaseFirestore.instance.collection('orders').doc(parentOrderId), {
            'status': 'driverAssigned',
            'driverIds': FieldValue.arrayUnion([driverId]),
          });
        }
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Accepted!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _rejectOrder(String docId, String driverId) async {
    _currentPopupOrderId = null;
    final docRef = FirebaseFirestore.instance.collection('sub_orders').doc(docId);
    
    // Add to rejected array and clear notified driver
    await docRef.update({
      'rejectedDrivers': FieldValue.arrayUnion([driverId]),
      'notifiedDriverId': FieldValue.delete(),
    });

    // Local dispatch fallback
    final driversSnap = await FirebaseFirestore.instance
        .collection('drivers')
        .where('isOnline', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .get();

    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order rejected.')));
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
      
      final d = doc.data();
      final dLat = (d['lat'] ?? 0.0).toDouble();
      final dLng = (d['lng'] ?? 0.0).toDouble();
      final rating = (d['rating'] ?? 5.0).toDouble();
      final workload = (d['activeOrders'] ?? 0).toInt();

      final distSq = (merchantLat - dLat) * (merchantLat - dLat) + (merchantLng - dLng) * (merchantLng - dLng);
      final score = (rating * 10) - (distSq * 1000) - (workload * 20);

      if (score > bestScore) {
        bestScore = score;
        bestDriver = doc.id;
      }
    }

    if (bestDriver != null) {
      // Keep status readyForPickup so the next notified driver's popup fires
      // and the Functions dispatch engine can also observe it.
      await docRef.update({
        'notifiedDriverId': bestDriver,
      });
    } else {
      await docRef.update({'status': 'driverUnavailable'});
    }
  }

  Widget _buildPrimaryActionButton(String status, String docId, Map<String, dynamic> data) {
    if (status == 'driverAssigned') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'onTheWayToMerchant'),
        child: const Text('Go to Store'),
      );
    } else if (status == 'onTheWayToMerchant') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'atMerchant'),
        child: const Text('Arrived at Store'),
      );
    } else if (status == 'atMerchant') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'pickedUp'),
        child: const Text('Pick Up Order'),
      );
    } else if (status == 'pickedUp') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'onTheWay'),
        child: const Text('Head to Customer'),
      );
    } else if (status == 'onTheWay') {
      return ElevatedButton(
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'arrived'),
        child: const Text('Arrived at Customer'),
      );
    } else if (status == 'arrived') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        onPressed: () => _updateOrderStatus(docId, data['parentOrderId'], 'delivered'),
        child: const Text('Mark Delivered'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSmartDeliveryCard(Map<String, dynamic> data) {
    final customerPhone = data['customerPhone'] ?? '';
    final lat = data['customerLat'] ?? 0.0;
    final lng = data['customerLng'] ?? 0.0;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.blue),
            onPressed: () => _launchUrl('tel:$customerPhone'),
            tooltip: 'Call Customer',
          ),
          IconButton(
            icon: const Icon(Icons.chat, color: Colors.green),
            onPressed: () => _launchUrl('https://wa.me/$customerPhone'),
            tooltip: 'WhatsApp Customer',
          ),
          IconButton(
            icon: const Icon(Icons.navigation, color: Colors.redAccent),
            onPressed: () => _launchUrl('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
            tooltip: 'Navigate',
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
  }

  Future<void> _updateOrderStatus(String subOrderId, String? parentOrderId, String newStatus) async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    batch.update(firestore.collection('sub_orders').doc(subOrderId), {'status': newStatus});

    if (parentOrderId != null) {
      batch.update(firestore.collection('orders').doc(parentOrderId), {'status': newStatus});
    }

    // Workload maintenance: free the driver back on delivery.
    final driverId = context.read<DriverAuthProvider>().user?.uid;
    if (newStatus == 'delivered' && driverId != null) {
      batch.update(firestore.collection('drivers').doc(driverId), {
        'activeOrders': FieldValue.increment(-1),
        'isAvailable': true,
      });
    }

    await batch.commit();
  }
}
