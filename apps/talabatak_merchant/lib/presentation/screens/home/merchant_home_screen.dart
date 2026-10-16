import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/merchant_auth_provider.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/orders_tab.dart';
import '../products/products_screen.dart';
import '../../../core/services/background_listener_service.dart';

class MerchantHomeScreen extends StatefulWidget {
  const MerchantHomeScreen({super.key});

  @override
  State<MerchantHomeScreen> createState() => _MerchantHomeScreenState();
}

class _MerchantHomeScreenState extends State<MerchantHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<MerchantAuthProvider>();
    final profile = auth.merchantProfile;

    if (profile == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Start listening for background notifications when user is logged in
    BackgroundListenerService.startListening(profile.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(profile.storeName),
        actions: [
          Switch(
            value: profile.isOpen,
            onChanged: (val) => auth.toggleOpenStatus(val),
            activeTrackColor: Colors.green,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DashboardTab(),
          OrdersTab(),
          ProductsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'Products'),
        ],
      ),
    );
  }
}
