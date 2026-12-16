import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';

/// Unit tests for [AddressEntity] domain entity.
///
/// Tests cover:
/// - Object construction and field access
/// - Value equality via Equatable
/// - copyWith behaviour
/// - Computed properties: fullAddress, locationLine, summary, hasSubDetails
void main() {
  // ─── Fixtures ──────────────────────────────────────────────────────────

  const fullAddress = AddressEntity(
    id: 'addr-001',
    userId: 'user-001',
    label: 'المنزل',
    addressLine1: 'شارع التحرير',
    addressLine2: 'أمام محطة المترو',
    buildingNumber: '15',
    floor: '3',
    apartment: 'B',
    latitude: 30.0444,
    longitude: 31.2357,
    city: 'القاهرة',
    area: 'وسط البلد',
    landmark: 'بجوار بنك مصر',
    isDefault: true,
    instructions: 'اتصل قبل الوصول',
  );

  const minimalAddress = AddressEntity(
    id: 'addr-002',
    userId: 'user-001',
    label: 'العمل',
    addressLine1: 'شارع النيل',
    latitude: 30.05,
    longitude: 31.24,
    isDefault: false,
  );

  // ─── Construction ──────────────────────────────────────────────────────

  group('AddressEntity construction', () {
    test('should correctly store all required fields', () {
      expect(fullAddress.id, 'addr-001');
      expect(fullAddress.userId, 'user-001');
      expect(fullAddress.label, 'المنزل');
      expect(fullAddress.addressLine1, 'شارع التحرير');
      expect(fullAddress.latitude, 30.0444);
      expect(fullAddress.longitude, 31.2357);
      expect(fullAddress.isDefault, isTrue);
    });

    test('should correctly store optional fields', () {
      expect(fullAddress.addressLine2, 'أمام محطة المترو');
      expect(fullAddress.buildingNumber, '15');
      expect(fullAddress.floor, '3');
      expect(fullAddress.apartment, 'B');
      expect(fullAddress.city, 'القاهرة');
      expect(fullAddress.area, 'وسط البلد');
      expect(fullAddress.landmark, 'بجوار بنك مصر');
      expect(fullAddress.instructions, 'اتصل قبل الوصول');
    });

    test('optional fields should be null when not provided', () {
      expect(minimalAddress.addressLine2, isNull);
      expect(minimalAddress.buildingNumber, isNull);
      expect(minimalAddress.floor, isNull);
      expect(minimalAddress.apartment, isNull);
      expect(minimalAddress.city, isNull);
      expect(minimalAddress.area, isNull);
      expect(minimalAddress.landmark, isNull);
      expect(minimalAddress.instructions, isNull);
    });
  });

  // ─── Equality ──────────────────────────────────────────────────────────

  group('AddressEntity equality', () {
    test('identical instances should be equal', () {
      const a = AddressEntity(
        id: 'addr-003',
        userId: 'u',
        label: 'test',
        addressLine1: 'street',
        latitude: 0,
        longitude: 0,
        isDefault: false,
      );
      const b = AddressEntity(
        id: 'addr-003',
        userId: 'u',
        label: 'test',
        addressLine1: 'street',
        latitude: 0,
        longitude: 0,
        isDefault: false,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different IDs should not be equal', () {
      const a = AddressEntity(
        id: 'addr-003',
        userId: 'u',
        label: 'test',
        addressLine1: 'street',
        latitude: 0,
        longitude: 0,
        isDefault: false,
      );
      const b = AddressEntity(
        id: 'addr-004',
        userId: 'u',
        label: 'test',
        addressLine1: 'street',
        latitude: 0,
        longitude: 0,
        isDefault: false,
      );
      expect(a, isNot(equals(b)));
    });
  });

  // ─── CopyWith ──────────────────────────────────────────────────────────

  group('AddressEntity.copyWith', () {
    test('should update specified fields only', () {
      final updated = fullAddress.copyWith(
        label: 'العمل',
        isDefault: false,
      );
      expect(updated.label, 'العمل');
      expect(updated.isDefault, isFalse);
      // Unchanged fields
      expect(updated.id, fullAddress.id);
      expect(updated.addressLine1, fullAddress.addressLine1);
      expect(updated.latitude, fullAddress.latitude);
    });

    test('should create a new distinct instance', () {
      final updated = fullAddress.copyWith(label: 'المسجد');
      expect(identical(fullAddress, updated), isFalse);
    });

    test('should preserve all fields when no args provided', () {
      final copy = fullAddress.copyWith();
      expect(copy, equals(fullAddress));
    });
  });

  // ─── Computed Properties ───────────────────────────────────────────────

  group('fullAddress getter', () {
    test('should combine all available address components including formattedAddress', () {
      final addressWithFormat = fullAddress.copyWith(
        formattedAddress: 'مصر، القاهرة، وسط البلد',
      );
      final result = addressWithFormat.fullAddress;
      expect(result, contains('مصر، القاهرة، وسط البلد'));
      expect(result, contains('مبنى 15'));
      expect(result, contains('طابق 3'));
      expect(result, contains('شقة B'));
    });

    test('should fallback to parts when formattedAddress is not available', () {
      final result = fullAddress.fullAddress;
      expect(result, contains('شارع التحرير'));
      expect(result, contains('أمام محطة المترو'));
      expect(result, contains('مبنى 15'));
      expect(result, contains('طابق 3'));
      expect(result, contains('شقة B'));
      expect(result, contains('وسط البلد'));
      expect(result, contains('القاهرة'));
    });

    test('minimal address should return addressLine1 only parts', () {
      final result = minimalAddress.fullAddress;
      expect(result, 'شارع النيل');
    });
  });

  group('locationLine getter', () {
    test('should combine area and city', () {
      final result = fullAddress.locationLine;
      expect(result, contains('وسط البلد'));
      expect(result, contains('القاهرة'));
    });

    test('should be empty when city and area are null', () {
      expect(minimalAddress.locationLine, isEmpty);
    });
  });

  group('summary getter', () {
    test('should return label and formattedAddress joined by dash if available', () {
      final address = fullAddress.copyWith(formattedAddress: 'القاهرة، مصر');
      expect(address.summary, 'المنزل — القاهرة، مصر');
    });

    test('should fallback to addressLine1 joined by dash', () {
      expect(fullAddress.summary, 'المنزل — شارع التحرير');
      expect(minimalAddress.summary, 'العمل — شارع النيل');
    });
  });

  group('hasSubDetails getter', () {
    test('should be true when buildingNumber is set', () {
      expect(fullAddress.hasSubDetails, isTrue);
    });

    test('should be false when no sub-location details', () {
      expect(minimalAddress.hasSubDetails, isFalse);
    });

    test('should be true with only floor set', () {
      final a = minimalAddress.copyWith(floor: '2');
      expect(a.hasSubDetails, isTrue);
    });

    test('should be true with only apartment set', () {
      final a = minimalAddress.copyWith(apartment: 'A1');
      expect(a.hasSubDetails, isTrue);
    });

    test('should be false with empty string values', () {
      final a = const AddressEntity(
        id: 'x',
        userId: 'u',
        label: 'l',
        addressLine1: 's',
        latitude: 0,
        longitude: 0,
        isDefault: false,
        buildingNumber: '',
        floor: '',
        apartment: '',
      );
      expect(a.hasSubDetails, isFalse);
    });
  });
}
