import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:talabatk/data/models/category_model.dart';
import 'package:talabatk/data/models/restaurant_model.dart';
import 'package:talabatk/data/models/menu_item_model.dart';
import 'package:talabatk/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const SeedApp());
}

class SeedApp extends StatefulWidget {
  const SeedApp({Key? key}) : super(key: key);

  @override
  State<SeedApp> createState() => _SeedAppState();
}

class _SeedAppState extends State<SeedApp> {
  String _status = 'Starting seeding process...';

  @override
  void initState() {
    super.initState();
    _seedData();
  }

  Future<void> _seedData() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    
    setState(() => _status = 'Creating mock data...');
    
    // Create Categories
    final categories = [
      const CategoryModel(id: 'cat_pizza', name: 'بيتزا', icon: '🍕', sortOrder: 1, isActive: true),
      const CategoryModel(id: 'cat_burger', name: 'برغر', icon: '🍔', sortOrder: 2, isActive: true),
      const CategoryModel(id: 'cat_koshary', name: 'كشري', icon: '🍲', sortOrder: 3, isActive: true),
      const CategoryModel(id: 'cat_grill', name: 'مشويات', icon: '🍖', sortOrder: 4, isActive: true),
      const CategoryModel(id: 'cat_sweets', name: 'حلويات', icon: '🍰', sortOrder: 5, isActive: true),
    ];
    
    for (final cat in categories) {
      batch.set(db.collection('categories').doc(cat.id), cat.toFirestore());
    }
    
    // Create Restaurants
    final restaurants = [
      RestaurantModel(
        id: 'res_pizza_king',
        name: 'Pizza King',
        description: 'أفضل بيتزا في المدينة',
        logoUrl: 'https://placehold.co/100x100/png?text=PK',
        rating: 4.5,
        reviewsCount: 120,
        deliveryFee: 15.0,
        minimumOrder: 50.0,
        estimatedDeliveryMinutes: 30,
        categoryIds: const ['cat_pizza'],
        isOpen: true,
        latitude: 30.0444,
        longitude: 31.2357,
        address: 'وسط البلد',
        createdAt: DateTime.now(),
      ),
      RestaurantModel(
        id: 'res_burger_hub',
        name: 'Burger Hub',
        description: 'برغر على الفحم',
        logoUrl: 'https://placehold.co/100x100/png?text=BH',
        rating: 4.8,
        reviewsCount: 300,
        deliveryFee: 10.0,
        minimumOrder: 40.0,
        estimatedDeliveryMinutes: 25,
        categoryIds: const ['cat_burger'],
        isOpen: true,
        latitude: 30.0450,
        longitude: 31.2360,
        address: 'الزمالك',
        createdAt: DateTime.now(),
      ),
      RestaurantModel(
        id: 'res_koshary_abo_tarek',
        name: 'كشري أبو طارق',
        description: 'الكشري الأصلي',
        logoUrl: 'https://placehold.co/100x100/png?text=AT',
        rating: 4.9,
        reviewsCount: 1500,
        deliveryFee: 5.0,
        minimumOrder: 20.0,
        estimatedDeliveryMinutes: 20,
        categoryIds: const ['cat_koshary'],
        isOpen: true,
        latitude: 30.0455,
        longitude: 31.2365,
        address: 'وسط البلد',
        createdAt: DateTime.now(),
      ),
      RestaurantModel(
        id: 'res_grill_master',
        name: 'Grill Master',
        description: 'مشويات طازجة',
        logoUrl: 'https://placehold.co/100x100/png?text=GM',
        rating: 4.6,
        reviewsCount: 200,
        deliveryFee: 20.0,
        minimumOrder: 100.0,
        estimatedDeliveryMinutes: 45,
        categoryIds: const ['cat_grill'],
        isOpen: true,
        latitude: 30.0460,
        longitude: 31.2370,
        address: 'المهندسين',
        createdAt: DateTime.now(),
      ),
      RestaurantModel(
        id: 'res_sweet_tooth',
        name: 'Sweet Tooth',
        description: 'حلويات شرقية وغربية',
        logoUrl: 'https://placehold.co/100x100/png?text=ST',
        rating: 4.7,
        reviewsCount: 400,
        deliveryFee: 12.0,
        minimumOrder: 30.0,
        estimatedDeliveryMinutes: 20,
        categoryIds: const ['cat_sweets'],
        isOpen: true,
        latitude: 30.0465,
        longitude: 31.2375,
        address: 'الدقي',
        createdAt: DateTime.now(),
      ),
    ];
    
    for (final res in restaurants) {
      batch.set(db.collection('restaurants').doc(res.id), res.toFirestore());
      
      // Create Menu Items for each restaurant
      for (int i = 1; i <= 5; i++) {
        final itemId = 'item_${res.id}_$i';
        final item = MenuItemModel(
          id: itemId,
          restaurantId: res.id,
          categoryId: res.categoryIds.first,
          name: 'طبق ${res.name} $i',
          description: 'وصف الطبق $i اللذيذ',
          price: 50.0 + (i * 10),
          isAvailable: true,
          sortOrder: i,
          createdAt: DateTime.now(),
        );
        
        batch.set(
          db.collection('restaurants').doc(res.id).collection('menu_items').doc(item.id),
          item.toFirestore(),
        );
      }
    }
    
    try {
      setState(() => _status = 'Committing to Firestore...');
      await batch.commit();
      setState(() {
        _status = 'Seeding completed successfully!\n'
            'Added ${categories.length} categories.\n'
            'Added ${restaurants.length} restaurants.\n'
            'Added ${restaurants.length * 5} menu items.';
      });
      print(_status);
    } catch (e) {
      setState(() => _status = 'Error during seeding: $e');
      print(_status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Firestore Seeder')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}
