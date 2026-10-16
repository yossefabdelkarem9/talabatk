import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'presentation/screens/dashboard/tabs/metrics_tab.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talabatak Admin Dashboard',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const AdminDashboardScreen(),
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talabatak Admin Panel')),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.store), label: Text('Merchants')),
              NavigationRailDestination(icon: Icon(Icons.directions_car), label: Text('Drivers')),
              NavigationRailDestination(icon: Icon(Icons.people), label: Text('Users')),
              NavigationRailDestination(icon: Icon(Icons.list_alt), label: Text('Orders')),
              NavigationRailDestination(icon: Icon(Icons.bar_chart), label: Text('Metrics')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _buildContent(),
          )
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return const MerchantsTab();
      case 1:
        return const DriversTab();
      case 2:
        return const UsersTab();
      case 3:
        return const OrdersTab();
      case 4:
        return const MetricsTab();
      default:
        return const Center(child: Text('Unknown'));
    }
  }
}

class MerchantsTab extends StatelessWidget {
  const MerchantsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('merchants').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final isActive = data['isActive'] ?? true;
            return ListTile(
              title: Text(data['storeName'] ?? data['email'] ?? 'Unknown Merchant'),
              subtitle: Text(isActive ? 'Active' : 'Suspended'),
              trailing: Switch(
                value: isActive,
                onChanged: (val) {
                  FirebaseFirestore.instance.collection('merchants').doc(docs[index].id).update({'isActive': val});
                },
              ),
            );
          },
        );
      },
    );
  }
}

class DriversTab extends StatelessWidget {
  const DriversTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('drivers').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final isActive = data['isActive'] ?? true;
            return ListTile(
              title: Text(data['name'] ?? data['email'] ?? 'Unknown Driver'),
              subtitle: Text(isActive ? 'Active' : 'Suspended'),
              trailing: Switch(
                value: isActive,
                onChanged: (val) {
                  FirebaseFirestore.instance.collection('drivers').doc(docs[index].id).update({'isActive': val});
                },
              ),
            );
          },
        );
      },
    );
  }
}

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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('sub_orders').orderBy('createdAt', descending: true).limit(_limit).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        return ListView.builder(
          controller: _scrollController,
          itemCount: docs.length + 1,
          itemBuilder: (context, index) {
            if (index == docs.length) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: docs.length >= _limit 
                    ? const CircularProgressIndicator() 
                    : const Text('No more orders.'),
                ),
              );
            }
            final data = docs[index].data() as Map<String, dynamic>;
            return ListTile(
              title: Text('Order ID: ${docs[index].id}'),
              subtitle: Text('Status: ${data['status']} | Merchant: ${data['merchantName']}'),
              trailing: PopupMenuButton<String>(
                onSelected: (action) async {
                  if (action == 'cancel') {
                    await FirebaseFirestore.instance.collection('sub_orders').doc(docs[index].id).update({'status': 'cancelled'});
                  } else if (action == 'reassign') {
                    // Logic to reassign driver
                    await FirebaseFirestore.instance.collection('sub_orders').doc(docs[index].id).update({'status': 'readyForPickup', 'driverId': FieldValue.delete(), 'notifiedDriverId': FieldValue.delete()});
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'cancel', child: Text('Cancel Order')),
                  const PopupMenuItem(value: 'reassign', child: Text('Reassign Driver')),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class UsersTab extends StatelessWidget {
  const UsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'customer').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final isBanned = data['isBanned'] ?? false;
            return ListTile(
              title: Text(data['name'] ?? data['email'] ?? 'Unknown User'),
              subtitle: Text(isBanned ? 'Banned' : 'Active'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: isBanned ? Colors.green : Colors.red),
                onPressed: () {
                  FirebaseFirestore.instance.collection('users').doc(docs[index].id).update({'isBanned': !isBanned});
                },
                child: Text(isBanned ? 'Unban' : 'Ban', style: const TextStyle(color: Colors.white)),
              ),
            );
          },
        );
      },
    );
  }
}
