class MerchantEntity {
  final String id;
  final String ownerUid;
  final String storeName;
  final String storeType;
  final String phone;
  final String email;
  final String logo;
  final String coverImage;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final bool isApproved;
  final bool isOpen;
  final String openingHours;
  final double rating;
  final DateTime createdAt;

  MerchantEntity({
    required this.id,
    required this.ownerUid,
    required this.storeName,
    required this.storeType,
    required this.phone,
    required this.email,
    required this.logo,
    required this.coverImage,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isApproved,
    required this.isOpen,
    required this.openingHours,
    required this.rating,
    required this.createdAt,
  });
}
