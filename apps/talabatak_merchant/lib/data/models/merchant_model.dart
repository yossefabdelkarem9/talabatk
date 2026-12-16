import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/merchant_entity.dart';

class MerchantModel extends MerchantEntity {
  MerchantModel({
    required super.id,
    required super.ownerUid,
    required super.storeName,
    required super.storeType,
    required super.phone,
    required super.email,
    required super.logo,
    required super.coverImage,
    required super.description,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.isApproved,
    required super.isOpen,
    required super.openingHours,
    required super.rating,
    required super.createdAt,
  });

  factory MerchantModel.fromJson(Map<String, dynamic> json, String id) {
    return MerchantModel(
      id: id,
      ownerUid: json['ownerUid'] ?? '',
      storeName: json['storeName'] ?? '',
      storeType: json['storeType'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      logo: json['logo'] ?? '',
      coverImage: json['coverImage'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      isApproved: json['isApproved'] ?? false,
      isOpen: json['isOpen'] ?? false,
      openingHours: json['openingHours'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ownerUid': ownerUid,
      'storeName': storeName,
      'storeType': storeType,
      'phone': phone,
      'email': email,
      'logo': logo,
      'coverImage': coverImage,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'isApproved': isApproved,
      'isOpen': isOpen,
      'openingHours': openingHours,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
