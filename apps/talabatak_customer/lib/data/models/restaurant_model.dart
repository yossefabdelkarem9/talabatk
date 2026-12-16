import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/restaurant_entity.dart';

/// Firestore data model for [RestaurantEntity].
///
/// ─── Firestore Schema ────────────────────────────────────────────────────
/// Path: restaurants/{restaurantId}
/// ```json
/// {
///   "name":                     "string",
///   "description":              "string?",
///   "logoUrl":                  "string",
///   "coverImageUrl":            "string?",
///   "rating":                   "number",   // 0.0 – 5.0
///   "reviewsCount":             "number",
///   "deliveryFee":              "number",   // EGP
///   "minimumOrder":             "number",   // EGP
///   "estimatedDeliveryMinutes": "number",
///   "categoryIds":              ["string"], // array of category IDs
///   "isOpen":                   "boolean",
///   "latitude":                 "number",
///   "longitude":                "number",
///   "address":                  "string",
///   "createdAt":                "Timestamp"
/// }
/// ```
class RestaurantModel extends RestaurantEntity {
  const RestaurantModel({
    required super.id,
    required super.name,
    super.description,
    required super.logoUrl,
    super.coverImageUrl,
    required super.rating,
    required super.reviewsCount,
    required super.deliveryFee,
    required super.minimumOrder,
    required super.estimatedDeliveryMinutes,
    required super.categoryIds,
    required super.isOpen,
    required super.latitude,
    required super.longitude,
    required super.address,
    super.createdAt,
  });

  // ─── Deserialization ─────────────────────────────────────────────────

  factory RestaurantModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return RestaurantModel(
      id: docId,
      name: data['storeName'] ?? data['name'] as String? ?? '',
      description: data['description'] as String?,
      logoUrl: data['logo'] ?? data['logoUrl'] as String? ?? '',
      coverImageUrl: data['coverImage'] ?? data['coverImageUrl'] as String?,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (data['reviewsCount'] as num?)?.toInt() ?? 0,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 10.0,
      minimumOrder: (data['minimumOrder'] as num?)?.toDouble() ?? 0.0,
      estimatedDeliveryMinutes:
          (data['estimatedDeliveryMinutes'] as num?)?.toInt() ?? 30,
      categoryIds: data['storeType'] != null ? [data['storeType']] : _parseStringList(data['categoryIds']),
      isOpen: data['isOpen'] as bool? ?? false,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      address: data['address'] as String? ?? '',
      createdAt: _parseTimestamp(data['createdAt']),
    );
  }

  factory RestaurantModel.fromMap(Map<String, dynamic> map) {
    return RestaurantModel.fromFirestore(map, map['id'] as String? ?? '');
  }

  factory RestaurantModel.fromEntity(RestaurantEntity entity) {
    return RestaurantModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      logoUrl: entity.logoUrl,
      coverImageUrl: entity.coverImageUrl,
      rating: entity.rating,
      reviewsCount: entity.reviewsCount,
      deliveryFee: entity.deliveryFee,
      minimumOrder: entity.minimumOrder,
      estimatedDeliveryMinutes: entity.estimatedDeliveryMinutes,
      categoryIds: entity.categoryIds,
      isOpen: entity.isOpen,
      latitude: entity.latitude,
      longitude: entity.longitude,
      address: entity.address,
      createdAt: entity.createdAt,
    );
  }

  // ─── Serialization ───────────────────────────────────────────────────

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'name': name,
      if (description != null) 'description': description,
      'logoUrl': logoUrl,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'deliveryFee': deliveryFee,
      'minimumOrder': minimumOrder,
      'estimatedDeliveryMinutes': estimatedDeliveryMinutes,
      'categoryIds': categoryIds,
      'isOpen': isOpen,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  /// Serialise to a plain map (for SharedPreferences JSON cache).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'logoUrl': logoUrl,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'deliveryFee': deliveryFee,
      'minimumOrder': minimumOrder,
      'estimatedDeliveryMinutes': estimatedDeliveryMinutes,
      'categoryIds': categoryIds,
      'isOpen': isOpen,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      if (createdAt != null) 'createdAt': createdAt!.millisecondsSinceEpoch,
    };
  }

  // ─── Private Helpers ─────────────────────────────────────────────────

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return const [];
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
