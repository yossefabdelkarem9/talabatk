import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tabs/merchants_tab.dart';
import 'tabs/drivers_tab.dart';
import 'tabs/users_tab.dart';
import 'tabs/orders_tab.dart';
import 'tabs/audit_tab.dart';
import 'tabs/metrics_tab.dart';

/// Main admin shell: navigation rail + 6 tabs.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 4;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Talabatak Admin Panel'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: Text(user?.email ?? '')),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) => setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.store), label: Text('التجار')),
              NavigationRailDestination(icon: Icon(Icons.directions_car), label: Text('السائقين')),
              NavigationRailDestination(icon: Icon(Icons.people), label: Text('العملاء')),
              NavigationRailDestination(icon: Icon(Icons.list_alt), label: Text('الطلبات')),
              NavigationRailDestination(icon: Icon(Icons.receipt_long), label: Text('سجل الأحداث')),
              NavigationRailDestination(icon: Icon(Icons.bar_chart), label: Text('المؤشرات')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: _buildContent()),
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
        return const AuditTab();
      case 5:
        return const MetricsTab();
      default:
        return const Center(child: Text('Unknown'));
    }
  }
}
