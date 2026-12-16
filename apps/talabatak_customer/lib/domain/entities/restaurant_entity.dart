import 'package:equatable/equatable.dart';

/// Pure domain entity representing a restaurant on the platform.
///
/// Captures identity, branding, operational status, and location.
/// Zero dependency on Flutter, Firebase, or any data layer.
class RestaurantEntity extends Equatable {
  const RestaurantEntity({
    required this.id,
    required this.name,
    this.description,
    required this.logoUrl,
    this.coverImageUrl,
    required this.rating,
    required this.reviewsCount,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.estimatedDeliveryMinutes,
    required this.categoryIds,
    required this.isOpen,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.createdAt,
  });

  /// Firestore document ID.
  final String id;

  /// Display name of the restaurant (Arabic preferred).
  final String name;

  /// Optional short description or tagline.
  final String? description;

  /// URL of the restaurant logo (square, displayed on card).
  final String logoUrl;

  /// Optional wide cover / hero image URL.
  final String? coverImageUrl;

  /// Aggregate rating (0.0 – 5.0).
  final double rating;

  /// Total number of reviews contributing to [rating].
  final int reviewsCount;

  /// Delivery fee in local currency (EGP).
  final double deliveryFee;

  /// Minimum order value to place an order.
  final double minimumOrder;

  /// Estimated delivery time in minutes.
  final int estimatedDeliveryMinutes;

  /// List of [CategoryEntity] IDs this restaurant belongs to.
  final List<String> categoryIds;

  /// Whether the restaurant is currently accepting orders.
  final bool isOpen;

  /// GPS latitude (WGS-84).
  final double latitude;

  /// GPS longitude (WGS-84).
  final double longitude;

  /// Human-readable address string.
  final String address;

  final DateTime? createdAt;

  // ─── Computed Properties ────────────────────────────────────────────

  /// True when rating is 4.5 or above.
  bool get isTopRated => rating >= 4.5;

  /// Formatted delivery fee string.
  /// Returns "مجاني" when fee is zero.
  String get deliveryFeeDisplay =>
      deliveryFee == 0 ? 'مجاني' : '${deliveryFee.toStringAsFixed(0)} ج.م';

  /// Formatted estimated delivery time.
  String get estimatedTimeDisplay => '$estimatedDeliveryMinutes دقيقة';

  /// Open/Closed status label.
  String get openStatusLabel => isOpen ? 'مفتوح' : 'مغلق';

  // ─── Value Equality ────────────────────────────────────────────────

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        logoUrl,
        coverImageUrl,
        rating,
        reviewsCount,
        deliveryFee,
        minimumOrder,
        estimatedDeliveryMinutes,
        categoryIds,
        isOpen,
        latitude,
        longitude,
        address,
        createdAt,
      ];

  // ─── CopyWith ──────────────────────────────────────────────────────

  RestaurantEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? logoUrl,
    String? coverImageUrl,
    double? rating,
    int? reviewsCount,
    double? deliveryFee,
    double? minimumOrder,
    int? estimatedDeliveryMinutes,
    List<String>? categoryIds,
    bool? isOpen,
    double? latitude,
    double? longitude,
    String? address,
    DateTime? createdAt,
  }) {
    return RestaurantEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      minimumOrder: minimumOrder ?? this.minimumOrder,
      estimatedDeliveryMinutes:
          estimatedDeliveryMinutes ?? this.estimatedDeliveryMinutes,
      categoryIds: categoryIds ?? this.categoryIds,
      isOpen: isOpen ?? this.isOpen,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'RestaurantEntity(id: $id, name: $name, isOpen: $isOpen, rating: $rating)';
}
