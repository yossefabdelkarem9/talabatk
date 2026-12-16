import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/data/models/order_model.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';

void main() {
  final tDate = DateTime(2026, 1, 1);
  final tOrderModel = OrderModel(
    id: 'o1',
    userId: 'u1',
    restaurantId: 'r1',
    restaurantName: 'Test Res',
    addressId: 'a1',
    addressText: 'Street 1',
    items: const [],
    subtotal: 100.0,
    deliveryFee: 15.0,
    taxes: 5.0,
    total: 120.0,
    status: OrderStatus.orderReceived,
    createdAt: tDate,
    updatedAt: tDate,
  );

  final tJson = {
    'userId': 'u1',
    'restaurantId': 'r1',
    'restaurantName': 'Test Res',
    'addressId': 'a1',
    'addressText': 'Street 1',
    'items': [],
    'subtotal': 100.0,
    'deliveryFee': 15.0,
    'taxes': 5.0,
    'total': 120.0,
    'status': 'orderReceived',
    'paymentMethod': 'cod',
    'createdAt': Timestamp.fromDate(tDate),
    'updatedAt': Timestamp.fromDate(tDate),
  };

  test('fromJson should return valid model', () {
    final result = OrderModel.fromJson(tJson, 'o1');
    expect(result, tOrderModel);
  });

  test('toJson should return valid map', () {
    final result = tOrderModel.toJson();
    expect(result, tJson);
  });
}
