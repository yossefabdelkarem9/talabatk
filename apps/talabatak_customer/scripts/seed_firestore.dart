import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:talabatak_customer/data/models/category_model.dart';
import 'package:talabatak_customer/data/models/restaurant_model.dart';
import 'package:talabatak_customer/data/models/menu_item_model.dart';
import 'package:talabatak_customer/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SeedApp());
}

class SeedApp extends StatefulWidget {
  const SeedApp({super.key});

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

    // Create 10 Categories
    final categories = [
      const CategoryModel(
          id: 'cat_pizza', name: 'بيتزا', icon: '🍕', sortOrder: 1, isActive: true),
      const CategoryModel(
          id: 'cat_burger', name: 'برغر', icon: '🍔', sortOrder: 2, isActive: true),
      const CategoryModel(
          id: 'cat_koshary', name: 'كشري', icon: '🍲', sortOrder: 3, isActive: true),
      const CategoryModel(
          id: 'cat_grill', name: 'مشويات', icon: '🍖', sortOrder: 4, isActive: true),
      const CategoryModel(
          id: 'cat_sweets', name: 'حلويات', icon: '🍰', sortOrder: 5, isActive: true),
      const CategoryModel(
          id: 'cat_drinks', name: 'مشروبات', icon: '🥤', sortOrder: 6, isActive: true),
      const CategoryModel(
          id: 'cat_shawarma', name: 'شاورما', icon: '🌯', sortOrder: 7, isActive: true),
      const CategoryModel(
          id: 'cat_seafood', name: 'مأكولات بحرية', icon: '🦐', sortOrder: 8, isActive: true),
      const CategoryModel(
          id: 'cat_breakfast', name: 'فطار', icon: '🥐', sortOrder: 9, isActive: true),
      const CategoryModel(
          id: 'cat_coffee', name: 'قهوة', icon: '☕', sortOrder: 10, isActive: true),
    ];

    for (final cat in categories) {
      batch.set(db.collection('categories').doc(cat.id), cat.toFirestore());
    }

    // Create 30 Restaurants with 15-20 menu items each
    final restaurants = _generateRestaurants();
    var totalMenuItems = 0;

    for (final res in restaurants) {
      batch.set(db.collection('restaurants').doc(res.id), res.toFirestore());

      // Create 15-20 menu items per restaurant
      final menuItems = _generateMenuItems(res);
      totalMenuItems += menuItems.length;

      for (final item in menuItems) {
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
            'Added $totalMenuItems menu items.';
      });
    } catch (e) {
      setState(() => _status = 'Error during seeding: $e');
    }
  }

  List<RestaurantModel> _generateRestaurants() {
    final restaurants = <RestaurantModel>[];
    final areas = ['وسط البلد', 'الزمالك', 'المهندسين', 'الدقي', 'مدينة نصر', 'الشيخ زايد'];
    final categoryGroups = [
      ['cat_pizza'],
      ['cat_burger'],
      ['cat_koshary'],
      ['cat_grill'],
      ['cat_sweets'],
      ['cat_drinks'],
      ['cat_shawarma'],
      ['cat_seafood'],
      ['cat_breakfast'],
      ['cat_coffee'],
    ];

    final restaurantTemplates = [
      ('بيتزا لينا', 'أفضل بيتزا إيطالية', 4.5),
      ('برجرجي', 'برغر على الفحم حار', 4.8),
      ('كشري أبو طارق', 'الكشري الأصلي الشهير', 4.9),
      ('شاورمة الشام', 'شاورما دمشقية اللذيذة', 4.7),
      ('سمك فايلت', 'مأكولات بحرية طازة يومياً', 4.6),
      ('حلويات السكر', 'حلويات شرقية وغربية', 4.7),
      ('مشويات مصر', 'مشويات بجودة عالية', 4.4),
      ('كافيه الرؤية', 'قهوة متخصصة وكيك', 4.8),
      ('فطارك', 'فطور صحي لذيذ', 4.5),
      ('مشروبات بدون سعرات', 'عصائر طازة يومياً', 4.6),
    ];

    var restaurantId = 1;

    for (int i = 0; i < 30; i++) {
      final template = restaurantTemplates[i % restaurantTemplates.length];
      final categoryId = categoryGroups[i % categoryGroups.length];
      final area = areas[i % areas.length];

      final baseLatitude = 30.0444 + (i % 10) * 0.001;
      final baseLongitude = 31.2357 + (i % 10) * 0.001;

      restaurants.add(
        RestaurantModel(
          id: 'res_${restaurantId.toString().padLeft(3, '0')}',
          name: '${template.$1} ${i + 1}',
          description: template.$2,
          logoUrl: 'https://placehold.co/200x200/FF6B6B/ffffff?text=${template.$1}',
          rating: (template.$3 + (i % 5) * 0.05).clamp(3.5, 5.0),
          reviewsCount: 50 + (i * 30),
          deliveryFee: (10 + (i % 5) * 5).toDouble(),
          minimumOrder: (30 + (i % 4) * 20).toDouble(),
          estimatedDeliveryMinutes: 20 + (i % 30),
          categoryIds: categoryId,
          isOpen: i % 3 != 0, // 2/3 open
          latitude: baseLatitude,
          longitude: baseLongitude,
          address: area,
          createdAt: DateTime.now(),
        ),
      );

      restaurantId++;
    }

    return restaurants;
  }

  List<MenuItemModel> _generateMenuItems(RestaurantModel restaurant) {
    final items = <MenuItemModel>[];

    final menuTemplates = {
      'cat_pizza': [
        ('مارجريتا', 'بيتزا بيضاء بالموتزاريلا', 120),
        ('بيبروني كلاسيك', 'بيتزا بالبيبروني والجبن', 140),
        ('فاهيتا الدجاج', 'بيتزا بشرائح الدجاج والفلفل', 130),
        ('مشكلة اللحوم', 'بيتزا بثلاث أنواع لحم', 160),
        ('خضار جنة', 'بيتزا بالخضار المتنوعة', 110),
        ('أربع أجبان', 'بيتزا بأربع أنواع جبن', 150),
        ('شرقية', 'بيتزا بالدجاج والزعتر', 125),
        ('برباريسكا', 'بيتزا حارة جداً', 135),
        ('بحرية', 'بيتزا بالروبيان والجمبري', 180),
        ('لحم مفروم', 'بيتزا باللحم المفروم', 140),
        ('دجاج باربكيو', 'دجاج مع صلصة باربكيو', 145),
        ('إيطالية', 'بيتزا حقيقية إيطالية', 155),
        ('بالثوم والأعشاب', 'بيتزا بالثوم والأعشاب الطازة', 115),
        ('سوبريما', 'بيتزا فاخرة بالمكونات المختارة', 170),
        ('دينر', 'بيتزا سميكة عميقة', 145),
      ],
      'cat_burger': [
        ('برجر بسيط', 'برجر لحم مع جبن', 95),
        ('برجر مزدوج', 'برجر مع قطعتي لحم', 120),
        ('تشيز برجر خاص', 'برجر بثلاث أنواع جبن', 130),
        ('بيكون برجر', 'برجر مع بيكون مقرمش', 140),
        ('فطر ودجاج', 'برجر دجاج بالفطر', 115),
        ('برجر حار', 'برجر بالفلفل الحار', 105),
        ('برجر صحي', 'برجر دجاج بدون دهون', 110),
        ('دوبل دوبل', 'برجر مزدوج بالمايو الخاص', 135),
        ('برجر حبش', 'برجر من لحم الحبش', 125),
        ('برجر نباتي', 'برجر بالخضار والفطر', 100),
        ('رويال برجر', 'برجر بيضة وبيكون', 130),
        ('برجر سويسري', 'برجر بالجبن السويسري الفاخر', 145),
        ('برجر شرقي', 'برجر بتتبيلة عربية', 115),
        ('ميجا برجر', 'برجر ضخم بمكونات متعددة', 160),
        ('برجر بسيط مع بطاطس', 'برجر مع بطاطس مقلية', 120),
      ],
      'cat_koshary': [
        ('كشري عادي', 'كشري بالأرز والعدس والمكرونة', 25),
        ('كشري بدون عدس', 'كشري بدون عدس', 25),
        ('كشري بالشرقسوة', 'كشري بالشرقسوة الإضافية', 30),
        ('كشري خاص', 'كشري برز وعدس وعدس أحمر', 35),
        ('كشري بسيط', 'كشري برز فقط', 20),
        ('كشري صحي', 'كشري بدون دهون', 28),
        ('دايت كشري', 'كشري دايت خفيف', 22),
        ('كشري جامبو', 'كشري بحصة ضخمة', 40),
        ('كشري بطاطس', 'كشري بطاطس مضافة', 30),
        ('كشري فلفل', 'كشري بالفلفل الحار', 26),
        ('كشري الشرقية', 'كشري بالطريقة الشرقية', 32),
        ('كشري موز', 'كشري بموز مضاف', 28),
        ('كشري كلاسيك', 'الكشري الكلاسيكي الأصلي', 27),
        ('كشري مكس', 'كشري بمكونات مختلفة', 35),
        ('كشري إقتصادي', 'كشري بسعر مناسب', 20),
      ],
      'cat_grill': [
        ('كباب حلة', 'كباب طازج مشوي', 180),
        ('شيش طاووق', 'دجاج مشوي بالتتبيلة', 160),
        ('كفتة مشوية', 'كفتة لحم مشوية', 170),
        ('ريش ضأن', 'ريش ضأن مشوية', 200),
        ('دجاج كامل', 'دجاج مشوي كامل', 220),
        ('نقانق مشوية', 'نقانق مشوية بالتوابل', 150),
        ('فخذ ضأن', 'فخذ ضأن مشوية', 250),
        ('صدور دجاج', 'صدور دجاج مشوية', 165),
        ('اللحم المفروم', 'لحم مفروم مشوي', 175),
        ('كباب في رغيف', 'كباب في خبز', 140),
        ('دجاج بالنعناع', 'دجاج مشوي بالنعناع', 155),
        ('لحم بالسمسم', 'لحم مشوي بالسمسم', 185),
        ('كبدة مشوية', 'كبدة مشوية طازة', 145),
        ('مشاوي مختلطة', 'مختار من المشاوي', 230),
        ('دجاج بالزعتر', 'دجاج مشوي بالزعتر', 160),
      ],
      'cat_shawarma': [
        ('شاورما دجاج', 'شاورما دجاج بالخبز', 50),
        ('شاورما لحم', 'شاورما لحم بالخبز', 60),
        ('شاورما مختلطة', 'شاورما دجاج ولحم', 70),
        ('شاورما دجاج بدون رز', 'شاورما دجاج بدون أرز', 45),
        ('شاورما لحم بدون رز', 'شاورما لحم بدون أرز', 55),
        ('شاورما كبيرة', 'شاورما حصة كبيرة', 85),
        ('شاورما برايم', 'شاورما باللحم الفاخر', 75),
        ('شاورما دجاج براص', 'شاورما دجاج براص', 65),
        ('شاورما بالفطر', 'شاورما دجاج بالفطر', 62),
        ('شاورما بالبصل', 'شاورما مع بصل مكرمل', 58),
        ('شاورما الشرقية', 'شاورما بالطريقة الشرقية', 68),
        ('شاورما بالجبن', 'شاورما مع جبن', 72),
        ('شاورما خاصة', 'شاورما بصلصة خاصة', 65),
        ('شاورما حارة', 'شاورما بالفلفل الحار', 55),
        ('شاورما مع سلطة', 'شاورما مع سلطة طازة', 60),
      ],
      'cat_seafood': [
        ('سمك فايلت', 'فايلت سمك طازة', 240),
        ('جمبري مشوي', 'جمبري مشوي بالزيت', 280),
        ('روبيان بالثوم', 'روبيان بصلصة الثوم', 270),
        ('أكل الاستاكوزا', 'استاكوزا طازة', 350),
        ('سرطان البحر', 'سرطان بحر مشوي', 320),
        ('محار مشوي', 'محار مشوي بالزيت', 290),
        ('سمك بحر', 'سمك بحر طازة', 250),
        ('سمك دنيس', 'دنيس مشوي', 260),
        ('سلمون', 'سلمون مشوي', 300),
        ('سمك ماكريل', 'ماكريل مشوي', 220),
        ('إستاكوزا بالزبدة', 'استاكوزا بصلصة الزبدة', 380),
        ('جمبري بالملح', 'جمبري مشوي بالملح', 275),
        ('سمك بالملح', 'سمك مشوي بالملح الخشن', 265),
        ('مأكولات بحرية مختلطة', 'مختار من البحر', 400),
        ('أخطبوط مشوي', 'أخطبوط مشوي طازة', 285),
      ],
      'cat_sweets': [
        ('بقلاوة', 'بقلاوة بالفستق', 35),
        ('كنافة', 'كنافة بالقشدة', 40),
        ('بسبوسة', 'بسبوسة بالجوز', 25),
        ('حلوى الشعيرية', 'حلوى الشعيرية بالسمسم', 30),
        ('معمول', 'معمول بالتمر', 28),
        ('حلوى البرتقال', 'حلوى البرتقال الشهيرة', 32),
        ('كيك الشوكولاتة', 'كيك شوكولاتة فاخر', 45),
        ('تارت الفراولة', 'تارت بالفراولة الطازة', 50),
        ('بودينج', 'بودينج بالشوكولاتة', 20),
        ('أيس كريم', 'أيس كريم بنكهات مختلفة', 25),
        ('كريم كراميل', 'كريم كراميل حار', 22),
        ('حلوى الجزر', 'حلوى الجزر الصحية', 30),
        ('زعفران', 'حلوى الزعفران الملكية', 55),
        ('ستوارة', 'ستوارة بالشوكولاتة', 35),
        ('حلويات متنوعة', 'طبق من الحلويات المختارة', 70),
      ],
      'cat_drinks': [
        ('عصير برتقال', 'عصير برتقال طازة', 25),
        ('عصير ليمون', 'عصير ليمون بارد', 20),
        ('عصير جوافة', 'عصير جوافة طازة', 22),
        ('عصير مانجو', 'عصير مانجو الملك', 30),
        ('عصير تمر هندي', 'عصير تمر هندي بارد', 18),
        ('عصير رمان', 'عصير رمان فاخر', 35),
        ('مشروب الزنجبيل', 'مشروب الزنجبيل الساخن', 22),
        ('الشاي الأسود', 'شاي أسود حار', 18),
        ('الشاي الأخضر', 'شاي أخضر صحي', 20),
        ('القهوة السوداء', 'قهوة سوداء قوية', 25),
        ('القهوة بالحليب', 'قهوة بالحليب والسكر', 28),
        ('كاكاو', 'كاكاو ساخن بالحليب', 25),
        ('عصير رائب', 'عصير رائب بارد', 15),
        ('مشروب الكركم', 'مشروب الكركم الدافئ', 20),
        ('كومبوت طازة', 'كومبوت بالفواكه المختلفة', 30),
      ],
      'cat_breakfast': [
        ('فول مدمس', 'فول مدمس تقليدي', 20),
        ('فتة الفول', 'فتة فول بالطحينة', 25),
        ('عيش بالجبن', 'عيش بالجبن البلدي', 22),
        ('بيض بالبصل', 'بيض مقلي بالبصل', 24),
        ('عجة البيض', 'عجة بيض بالخضار', 28),
        ('جبن بيضاء', 'جبن بيضاء طازة', 20),
        ('زبادي بالعسل', 'زبادي مع عسل نحل', 22),
        ('جبنة رومية', 'جبنة رومية مع زيتون', 25),
        ('حمص باللبنة', 'حمص بلبنة طازة', 26),
        ('عيش سن', 'عيش سن مع الزيت والزعتر', 18),
        ('طحينة', 'طحينة بالتمر', 24),
        ('شكشوكة', 'شكشوكة بالطماطم والبيض', 30),
        ('معجنة', 'معجنة بالجبن والسمسم', 28),
        ('بانيه بيض', 'بانيه البيض مقرمش', 26),
        ('سلامي وجبن', 'سلامي مع جبن بيضاء', 32),
      ],
      'cat_coffee': [
        ('إسبريسو', 'إسبريسو قوي', 30),
        ('كابتشينو', 'كابتشينو بالحليب', 35),
        ('لاتيه', 'قهوة لاتيه فاخرة', 38),
        ('أمريكانو', 'قهوة أمريكانو', 28),
        ('موكا', 'موكا بالشوكولاتة', 40),
        ('ماكياتو', 'قهوة ماكياتو', 35),
        ('فلات وايت', 'فلات وايت احترافي', 42),
        ('كورتادو', 'كورتادو بالحليب', 32),
        ('قهوة تركية', 'قهوة تركية تقليدية', 25),
        ('قهوة عربية', 'قهوة عربية بالهيل', 22),
        ('قهوة بالقرفة', 'قهوة مع القرفة الدافئة', 28),
        ('أفوجاتو', 'أفوجاتو مع أيس كريم', 45),
        ('فريد كابتشينو', 'كابتشينو بارد', 35),
        ('قهوة الجزر', 'قهوة الجزر الصحية', 30),
        ('كاراميل لاتيه', 'لاتيه بصلصة الكراميل', 42),
      ],
    };

    var sortOrder = 1;
    final categoryId = restaurant.categoryIds.first;
    final menuTemplate = menuTemplates[categoryId] ?? menuTemplates.values.first;

    for (final (name, desc, price) in menuTemplate) {
      items.add(
        MenuItemModel(
          id: 'item_${restaurant.id}_${sortOrder.toString().padLeft(2, '0')}',
          restaurantId: restaurant.id,
          categoryId: categoryId,
          name: name,
          description: desc,
          price: price.toDouble(),
          discountPrice: price > 100 ? (price * 0.85).toDouble() : null,
          imageUrl: 'https://placehold.co/300x300/FF6B6B/ffffff?text=$name',
          isAvailable: true,
          sortOrder: sortOrder,
          createdAt: DateTime.now(),
        ),
      );
      sortOrder++;
    }

    return items;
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
