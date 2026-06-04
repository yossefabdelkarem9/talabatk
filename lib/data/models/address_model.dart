import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/address_entity.dart';

/// Firestore data model for [AddressEntity].
///
/// ─── Firestore Schema ────────────────────────────────────────────────────
/// Path: users/{userId}/addresses/{addressId}
/// ```json
/// {
///   "userId":        "string",
///   "label":         "string",      // e.g. "المنزل"
///   "addressLine1":  "string",      // primary street / geocoded address
///   "addressLine2":  "string?",
///   "buildingNumber":"string?",
///   "floor":         "string?",
///   "apartment":     "string?",
///   "latitude":      "number",
///   "longitude":     "number",
///   "city":          "string?",
///   "area":          "string?",
///   "landmark":      "string?",
///   "isDefault":     "boolean",
///   "instructions":  "string?",
///   "createdAt":     "Timestamp",
///   "updatedAt":     "Timestamp"
/// }
/// ```
class AddressModel extends AddressEntity {
  const AddressModel({
    required super.id,
    required super.userId,
    required super.label,
    required super.addressLine1,
    super.addressLine2,
    super.buildingNumber,
    super.floor,
    super.apartment,
    required super.latitude,
    required super.longitude,
    super.city,
    super.area,
    super.landmark,
    required super.isDefault,
    super.instructions,
    super.createdAt,
    super.updatedAt,
  });

  // ─── Deserialization ─────────────────────────────────────────────────

  /// Construct from a Firestore document snapshot.
  factory AddressModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return AddressModel(
      id: docId,
      userId: data['userId'] as String? ?? '',
      label: data['label'] as String? ?? data['title'] as String? ?? '',
      addressLine1: data['addressLine1'] as String? ??
          data['street'] as String? ?? '',
      addressLine2: data['addressLine2'] as String?,
      buildingNumber:
          data['buildingNumber'] as String? ?? data['building'] as String?,
      floor: data['floor'] as String?,
      apartment: data['apartment'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      city: data['city'] as String?,
      area: data['area'] as String?,
      landmark: data['landmark'] as String?,
      isDefault: data['isDefault'] as bool? ?? false,
      instructions: data['instructions'] as String?,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  /// Construct from a raw map with 'id' injected by [FirestoreService].
  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel.fromFirestore(map, map['id'] as String? ?? '');
  }

  /// Convert a domain [AddressEntity] to [AddressModel].
  factory AddressModel.fromEntity(AddressEntity entity) {
    return AddressModel(
      id: entity.id,
      userId: entity.userId,
      label: entity.label,
      addressLine1: entity.addressLine1,
      addressLine2: entity.addressLine2,
      buildingNumber: entity.buildingNumber,
      floor: entity.floor,
      apartment: entity.apartment,
      latitude: entity.latitude,
      longitude: entity.longitude,
      city: entity.city,
      area: entity.area,
      landmark: entity.landmark,
      isDefault: entity.isDefault,
      instructions: entity.instructions,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // ─── Serialization ───────────────────────────────────────────────────

  /// Convert to a Firestore-ready map.
  ///
  /// [FieldValue.serverTimestamp()] is used so the authoritative clock
  /// comes from the Firestore server, not the device.
  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return <String, dynamic>{
      'userId': userId,
      'label': label,
      'addressLine1': addressLine1,
      if (addressLine2 != null) 'addressLine2': addressLine2,
      if (buildingNumber != null) 'buildingNumber': buildingNumber,
      if (floor != null) 'floor': floor,
      if (apartment != null) 'apartment': apartment,
      'latitude': latitude,
      'longitude': longitude,
      if (city != null) 'city': city,
      if (area != null) 'area': area,
      if (landmark != null) 'landmark': landmark,
      'isDefault': isDefault,
      if (instructions != null) 'instructions': instructions,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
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
