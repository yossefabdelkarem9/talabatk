import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/data/models/address_model.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';

void main() {
  group('AddressModel Serialization/Deserialization', () {
    test('fromMap should parse all fields including new geocoded fields correctly', () {
      final map = {
        'id': '123',
        'userId': 'user1',
        'label': 'Home',
        'addressLine1': '123 Test St',
        'latitude': 30.0,
        'longitude': 31.0,
        'country': 'Egypt',
        'city': 'Cairo',
        'area': 'Maadi',
        'street': 'Test St',
        'building': '5',
        'formattedAddress': 'Egypt, Cairo, Maadi, Test St, Building 5',
        'isDefault': true,
      };

      final model = AddressModel.fromMap(map);

      expect(model.id, '123');
      expect(model.userId, 'user1');
      expect(model.label, 'Home');
      expect(model.addressLine1, '123 Test St');
      expect(model.latitude, 30.0);
      expect(model.longitude, 31.0);
      expect(model.country, 'Egypt');
      expect(model.city, 'Cairo');
      expect(model.area, 'Maadi');
      expect(model.street, 'Test St');
      expect(model.formattedAddress, 'Egypt, Cairo, Maadi, Test St, Building 5');
      expect(model.isDefault, true);
    });

    test('toFirestore should omit null fields', () {
      final entity = AddressEntity(
        id: '1',
        userId: 'u1',
        label: 'Home',
        addressLine1: 'Main St',
        latitude: 30.0,
        longitude: 31.0,
        isDefault: true,
      );

      final model = AddressModel.fromEntity(entity);
      final map = model.toFirestore();

      expect(map.containsKey('country'), false);
      expect(map.containsKey('city'), false);
      expect(map.containsKey('street'), false);
      expect(map.containsKey('formattedAddress'), false);
    });

    test('toFirestore should include populated fields', () {
      final entity = AddressEntity(
        id: '1',
        userId: 'u1',
        label: 'Home',
        addressLine1: 'Main St',
        latitude: 30.0,
        longitude: 31.0,
        country: 'Egypt',
        city: 'Cairo',
        area: 'Maadi',
        street: 'Main St',
        formattedAddress: 'Egypt, Cairo, Maadi, Main St',
        isDefault: true,
      );

      final model = AddressModel.fromEntity(entity);
      final map = model.toFirestore();

      expect(map['country'], 'Egypt');
      expect(map['city'], 'Cairo');
      expect(map['area'], 'Maadi');
      expect(map['street'], 'Main St');
      expect(map['formattedAddress'], 'Egypt, Cairo, Maadi, Main St');
    });
  });
}
