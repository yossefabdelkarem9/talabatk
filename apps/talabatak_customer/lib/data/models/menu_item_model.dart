import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/menu_item_entity.dart';

/// Firestore data model for [MenuItemEntity].
///
/// ─── Firestore Schema ────────────────────────────────────────────────────
/// Path: restaurants/{restaurantId}/menu_items/{itemId}
/// ```json
/// {
///   "restaurantId":  "string",
///   "categoryId":    "string",
///   "name":          "string",
///   "description":   "string?",
///   "price":         "number",
///   "discountPrice": "number?",
///   "imageUrl":      "string?",
///   "isAvailable":   "boolean",
///   "sortOrder":     "number",
///   "createdAt":     "Timestamp"
/// }
/// ```
class MenuItemModel extends MenuItemEntity {
  const MenuItemModel({
    required super.id,
    required super.restaurantId,
    required super.categoryId,
    required super.name,
    super.description,
    required super.price,
    super.discountPrice,
    super.imageUrl,
    required super.isAvailable,
    required super.sortOrder,
    super.createdAt,
  });

  // ─── Deserialization ─────────────────────────────────────────────────

  factory MenuItemModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
    String restaurantId,
  ) {
    return MenuItemModel(
      id: docId,
      restaurantId: data['merchantId'] ?? data['restaurantId'] as String? ?? restaurantId,
      categoryId: data['category'] ?? data['categoryId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String?,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: (data['discountPrice'] as num?)?.toDouble(),
      imageUrl: (data['images'] is List && (data['images'] as List).isNotEmpty) ? (data['images'] as List)[0] : data['imageUrl'] as String?,
      isAvailable: data['isAvailable'] as bool? ?? true,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: _parseTimestamp(data['createdAt']),
    );
  }

  factory MenuItemModel.fromMap(
    Map<String, dynamic> map,
    String restaurantId,
  ) {
    return MenuItemModel.fromFirestore(
      map,
      map['id'] as String? ?? '',
      restaurantId,
    );
  }

  factory MenuItemModel.fromEntity(MenuItemEntity entity) {
    return MenuItemModel(
      id: entity.id,
      restaurantId: entity.restaurantId,
      categoryId: entity.categoryId,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      discountPrice: entity.discountPrice,
      imageUrl: entity.imageUrl,
      isAvailable: entity.isAvailable,
      sortOrder: entity.sortOrder,
      createdAt: entity.createdAt,
    );
  }

  // ─── Serialization ───────────────────────────────────────────────────

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'name': name,
      if (description != null) 'description': description,
      'price': price,
      if (discountPrice != null) 'discountPrice': discountPrice,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'sortOrder': sortOrder,
    };
  }

  // ─── Helpers ─────────────────────────────────────────────────────────

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
