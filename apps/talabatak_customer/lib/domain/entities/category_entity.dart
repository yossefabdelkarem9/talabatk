import 'package:equatable/equatable.dart';

/// Pure domain entity representing a restaurant category.
///
/// Examples: بيتزا، برغر، كشري، دجاج، حلويات، قهوة، صحي
///
/// Zero dependency on Flutter, Firebase, or any data layer.
class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    this.imageUrl,
    required this.sortOrder,
    required this.isActive,
  });

  /// Firestore document ID.
  final String id;

  /// Arabic display name (e.g. "بيتزا", "برغر").
  final String name;

  /// Icon identifier — emoji (e.g. "🍕") or icon name for rendering.
  final String icon;

  /// Optional remote image URL for category banner.
  final String? imageUrl;

  /// Display sort order — lower value appears first.
  final int sortOrder;

  /// Whether this category is currently shown to users.
  final bool isActive;

  // ─── Value Equality ────────────────────────────────────────────────

  @override
  List<Object?> get props => [id, name, icon, imageUrl, sortOrder, isActive];

  // ─── CopyWith ──────────────────────────────────────────────────────

  CategoryEntity copyWith({
    String? id,
    String? name,
    String? icon,
    String? imageUrl,
    int? sortOrder,
    bool? isActive,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() =>
      'CategoryEntity(id: $id, name: $name, isActive: $isActive)';
}
