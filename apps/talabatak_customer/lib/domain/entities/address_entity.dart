import 'package:equatable/equatable.dart';

/// Pure domain entity representing a saved delivery address.
///
/// ─── Field Design ────────────────────────────────────────────────────────
/// The entity captures both geocoded components (city, area, landmark) for
/// display, and GPS coordinates (latitude, longitude) for map rendering and
/// delivery routing. The label/addressLine fields provide user-friendly
/// short-form display while full detail is available via [fullAddress].
///
/// Has zero dependency on Flutter, Firebase, or any data layer.
class AddressEntity extends Equatable {
  const AddressEntity({
    required this.id,
    required this.userId,
    required this.label,
    required this.addressLine1,
    this.addressLine2,
    this.buildingNumber,
    this.floor,
    this.apartment,
    required this.latitude,
    required this.longitude,
    this.country,
    this.city,
    this.area,
    this.street,
    this.landmark,
    this.formattedAddress,
    required this.isDefault,
    this.instructions,
    this.createdAt,
    this.updatedAt,
  });

  /// Firestore document ID.
  final String id;

  /// UID of the owning user — matches the Firestore sub-collection path.
  final String userId;

  /// User-facing short label shown in selectors (e.g. "المنزل", "العمل").
  final String label;

  /// Primary address line (street name or reverse-geocoded result).
  final String addressLine1;

  /// Optional secondary address line for extra detail.
  final String? addressLine2;

  /// Optional building name or number.
  final String? buildingNumber;

  /// Optional floor identifier (supports "أرضي", "B1", "3", etc.).
  final String? floor;

  /// Optional apartment or unit number.
  final String? apartment;

  /// GPS latitude (WGS-84).
  final double latitude;

  /// GPS longitude (WGS-84).
  final double longitude;

  /// Country name (e.g. "مصر").
  final String? country;

  /// City name from reverse geocoding (e.g. "القاهرة").
  final String? city;

  /// Sub-area or neighbourhood (e.g. "المعادي", "مدينة نصر").
  final String? area;

  /// Street name or identifier.
  final String? street;

  /// Nearby landmark to help driver locate the address.
  final String? landmark;

  /// Full reverse-geocoded string as fallback or primary display.
  final String? formattedAddress;

  /// Whether this is the user's active default address.
  final bool isDefault;

  /// Optional delivery instructions for the driver.
  final String? instructions;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  // ─── Domain Logic ────────────────────────────────────────────────────

  /// True if any sub-location detail (building / floor / apt) is available.
  bool get hasSubDetails =>
      (buildingNumber?.isNotEmpty ?? false) ||
      (floor?.isNotEmpty ?? false) ||
      (apartment?.isNotEmpty ?? false);

  /// Human-readable full address combining all available components.
  String get fullAddress {
    if (formattedAddress != null && formattedAddress!.isNotEmpty) {
      // Add sub-details if they exist
      final extras = <String>[];
      if (buildingNumber != null && buildingNumber!.isNotEmpty) extras.add('مبنى $buildingNumber');
      if (floor != null && floor!.isNotEmpty) extras.add('طابق $floor');
      if (apartment != null && apartment!.isNotEmpty) extras.add('شقة $apartment');
      if (extras.isEmpty) return formattedAddress!;
      return '$formattedAddress، ${extras.join('، ')}';
    }

    final parts = <String>[addressLine1];
    if (addressLine2 != null && addressLine2!.isNotEmpty) {
      parts.add(addressLine2!);
    }
    if (street != null && street!.isNotEmpty && street != addressLine1) {
      parts.add(street!);
    }
    if (buildingNumber != null && buildingNumber!.isNotEmpty) {
      parts.add('مبنى $buildingNumber');
    }
    if (floor != null && floor!.isNotEmpty) {
      parts.add('طابق $floor');
    }
    if (apartment != null && apartment!.isNotEmpty) {
      parts.add('شقة $apartment');
    }
    if (area != null && area!.isNotEmpty) {
      parts.add(area!);
    }
    if (city != null && city!.isNotEmpty) {
      parts.add(city!);
    }
    if (country != null && country!.isNotEmpty) {
      parts.add(country!);
    }
    return parts.join('، ');
  }

  /// Short one-line summary shown in compact list tiles.
  String get summary => '$label — ${formattedAddress ?? addressLine1}';

  /// Display string for city/area context line.
  String get locationLine {
    final parts = <String>[];
    if (area != null && area!.isNotEmpty) parts.add(area!);
    if (city != null && city!.isNotEmpty) parts.add(city!);
    return parts.join('، ');
  }

  // ─── Value Equality ──────────────────────────────────────────────────

  @override
  List<Object?> get props => [
        id,
        userId,
        label,
        addressLine1,
        addressLine2,
        buildingNumber,
        floor,
        apartment,
        latitude,
        longitude,
        country,
        city,
        area,
        street,
        landmark,
        formattedAddress,
        isDefault,
        instructions,
        createdAt,
        updatedAt,
      ];

  // ─── CopyWith ────────────────────────────────────────────────────────

  AddressEntity copyWith({
    String? id,
    String? userId,
    String? label,
    String? addressLine1,
    String? addressLine2,
    String? buildingNumber,
    String? floor,
    String? apartment,
    double? latitude,
    double? longitude,
    String? country,
    String? city,
    String? area,
    String? street,
    String? landmark,
    String? formattedAddress,
    bool? isDefault,
    String? instructions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AddressEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      buildingNumber: buildingNumber ?? this.buildingNumber,
      floor: floor ?? this.floor,
      apartment: apartment ?? this.apartment,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      country: country ?? this.country,
      city: city ?? this.city,
      area: area ?? this.area,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      isDefault: isDefault ?? this.isDefault,
      instructions: instructions ?? this.instructions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'AddressEntity(id: $id, label: $label, isDefault: $isDefault)';
}
