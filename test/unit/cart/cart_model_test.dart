import 'package:flutter_test/flutter_test.dart';
import 'package:talabatk/data/models/cart_item_model.dart';
import 'package:talabatk/data/models/cart_model.dart';

void main() {
  group('CartModel', () {
    const itemModel = CartItemModel(
      menuItemId: 'm1',
      restaurantId: 'r1',
      name: 'Pizza',
      unitPrice: 100.0,
      quantity: 1,
    );

    const cartModel = CartModel(
      restaurantId: 'r1',
      restaurantName: 'Test Res',
      items: [itemModel],
      deliveryFee: 15.0,
      taxes: 5.0,
    );

    test('should convert to JSON correctly', () {
      final json = cartModel.toJson();

      expect(json['restaurantId'], 'r1');
      expect(json['restaurantName'], 'Test Res');
      expect(json['deliveryFee'], 15.0);
      expect(json['taxes'], 5.0);
      
      final items = json['items'] as List;
      expect(items.length, 1);
      expect(items[0]['menuItemId'], 'm1');
      expect(items[0]['unitPrice'], 100.0);
      expect(items[0]['quantity'], 1);
    });

    test('should construct from JSON correctly', () {
      final json = {
        'restaurantId': 'r2',
        'restaurantName': 'Another Res',
        'items': [
          {
            'menuItemId': 'm2',
            'restaurantId': 'r2',
            'name': 'Pasta',
            'unitPrice': 70.0,
            'quantity': 2,
          }
        ],
        'deliveryFee': 20.0,
        'taxes': 10.0,
      };

      final model = CartModel.fromJson(json);

      expect(model.restaurantId, 'r2');
      expect(model.restaurantName, 'Another Res');
      expect(model.deliveryFee, 20.0);
      expect(model.taxes, 10.0);
      expect(model.items.length, 1);
      expect(model.items[0].menuItemId, 'm2');
      expect(model.items[0].unitPrice, 70.0);
      expect(model.items[0].quantity, 2);
    });
  });
}
