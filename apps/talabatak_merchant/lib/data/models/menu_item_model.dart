import 'package:cloud_firestore/cloud_firestore.dart';

/// Mirrors the customer app's restaurants/{id}/menu_items document shape so
/// merchant products appear directly in the storefront catalog.
class MenuItemModel {
  final String id;
  final String restaurantId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String imageUrl;
  final bool isAvailable;
  final int sortOrder;
  final DateTime? createdAt;

  MenuItemModel({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    this.description = '',
    required this.price,
    this.discountPrice,
    this.imageUrl = '',
    this.isAvailable = true,
    this.sortOrder = 0,
    this.createdAt,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json, String id) {
    return MenuItemModel(
      id: id,
      restaurantId: (json['restaurantId'] as String?) ?? '',
      categoryId: (json['categoryId'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (json['discountPrice'] as num?)?.toDouble(),
      imageUrl: (json['imageUrl'] as String?) ?? '',
      isAvailable: (json['isAvailable'] as bool?) ?? true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      if (discountPrice != null) 'discountPrice': discountPrice,
      if (imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'sortOrder': sortOrder,
    };
  }
}
