import 'package:equatable/equatable.dart';

/// Pure domain entity representing a single item on a restaurant's menu.
///
/// Supports both regular and discounted pricing, availability toggles,
/// and optional imagery.
///
/// Zero dependency on Flutter, Firebase, or any data layer.
class MenuItemEntity extends Equatable {
  const MenuItemEntity({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    required this.isAvailable,
    required this.sortOrder,
    this.createdAt,
  });

  /// Firestore document ID.
  final String id;

  /// Parent restaurant ID — matches the Firestore path.
  final String restaurantId;

  /// Category ID used for grouping items in the menu view.
  final String categoryId;

  /// Arabic display name of the item.
  final String name;

  /// Optional description shown in detail cards.
  final String? description;

  /// Regular price in local currency (EGP).
  final double price;

  /// Optional sale price. When set, [effectivePrice] returns this value.
  final double? discountPrice;

  /// Optional remote image URL.
  final String? imageUrl;

  /// Whether this item is currently orderable.
  final bool isAvailable;

  /// Display sort order within its category — lower appears first.
  final int sortOrder;

  final DateTime? createdAt;

  // ─── Computed Properties ────────────────────────────────────────────

  /// The price the customer pays: [discountPrice] if set, else [price].
  double get effectivePrice => discountPrice ?? price;

  /// True when [discountPrice] is set and less than [price].
  bool get hasDiscount =>
      discountPrice != null && discountPrice! < price;

  /// Integer discount percentage (0–100).
  /// Returns 0 when [hasDiscount] is false.
  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }

  /// Formatted effective price string.
  String get priceDisplay => '${effectivePrice.toStringAsFixed(2)} ج.م';

  /// Formatted original price string (shown as strikethrough when on sale).
  String get originalPriceDisplay => '${price.toStringAsFixed(2)} ج.م';

  // ─── Value Equality ────────────────────────────────────────────────

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        categoryId,
        name,
        description,
        price,
        discountPrice,
        imageUrl,
        isAvailable,
        sortOrder,
        createdAt,
      ];

  // ─── CopyWith ──────────────────────────────────────────────────────

  MenuItemEntity copyWith({
    String? id,
    String? restaurantId,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    double? discountPrice,
    String? imageUrl,
    bool? isAvailable,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return MenuItemEntity(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'MenuItemEntity(id: $id, name: $name, price: $price, '
      'discountPrice: $discountPrice, isAvailable: $isAvailable)';
}
