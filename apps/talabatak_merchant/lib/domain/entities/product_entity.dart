class ProductEntity {
  final String id;
  final String merchantId;
  final String name;
  final String description;
  final double price;
  final double discountPrice;
  final List<String> images;
  final String category;
  final int stock;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductEntity({
    required this.id,
    required this.merchantId,
    required this.name,
    required this.description,
    required this.price,
    required this.discountPrice,
    required this.images,
    required this.category,
    required this.stock,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });
}
