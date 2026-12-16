import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/category_entity.dart';

/// Firestore data model for [CategoryEntity].
///
/// ─── Firestore Schema ────────────────────────────────────────────────────
/// Path: categories/{categoryId}
/// ```json
/// {
///   "name":      "string",    // Arabic display name e.g. "بيتزا"
///   "icon":      "string",    // emoji or icon identifier e.g. "🍕"
///   "imageUrl":  "string?",   // remote banner image URL
///   "sortOrder": "number",    // display order ascending
///   "isActive":  "boolean"
/// }
/// ```
class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.icon,
    super.imageUrl,
    required super.sortOrder,
    required super.isActive,
  });

  // ─── Deserialization ─────────────────────────────────────────────────

  factory CategoryModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return CategoryModel(
      id: docId,
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? '🍽️',
      imageUrl: data['imageUrl'] as String?,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel.fromFirestore(map, map['id'] as String? ?? '');
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      icon: entity.icon,
      imageUrl: entity.imageUrl,
      sortOrder: entity.sortOrder,
      isActive: entity.isActive,
    );
  }

  // ─── Serialization ───────────────────────────────────────────────────

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'name': name,
      'icon': icon,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  /// Serialise to a plain map (for SharedPreferences JSON cache).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'icon': icon,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  // ─── Helpers ─────────────────────────────────────────────────────────

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  // Suppress unused warning — kept for API symmetry with other models.
  static DateTime? parseTimestamp(dynamic value) => _parseTimestamp(value);
}
