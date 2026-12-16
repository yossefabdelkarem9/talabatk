import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/data/models/cart_item_model.dart';
import 'package:talabatak_customer/data/models/cart_model.dart';

void main() {
  group('CartModel & MerchantCartGroupModel', () {
    const itemModel = CartItemModel(
      menuItemId: 'm1',
      merchantId: 'r1',
      name: 'Pizza',
      unitPrice: 100.0,
      quantity: 1,
    );

    const groupModel = MerchantCartGroupModel(
      merchantId: 'r1',
      merchantName: 'Test Res',
      items: [itemModel],
      deliveryFee: 15.0,
      taxes: 5.0,
    );

    const cartModel = CartModel(
      merchantGroups: [groupModel],
    );

    test('should convert to JSON correctly', () {
      final json = cartModel.toJson();
      
      final groups = json['merchantGroups'] as List;
      expect(groups.length, 1);
      final g = groups[0];

      expect(g['merchantId'], 'r1');
      expect(g['merchantName'], 'Test Res');
      expect(g['deliveryFee'], 15.0);
      expect(g['taxes'], 5.0);
      
      final items = g['items'] as List;
      expect(items.length, 1);
      expect(items[0]['menuItemId'], 'm1');
      expect(items[0]['unitPrice'], 100.0);
      expect(items[0]['quantity'], 1);
    });

    test('should construct from JSON correctly', () {
      final json = {
        'merchantGroups': [
          {
            'merchantId': 'r2',
            'merchantName': 'Another Res',
            'items': [
              {
                'menuItemId': 'm2',
                'merchantId': 'r2',
                'name': 'Pasta',
                'unitPrice': 70.0,
                'quantity': 2,
              }
            ],
            'deliveryFee': 20.0,
            'taxes': 10.0,
          }
        ]
      };

      final model = CartModel.fromJson(json);

      expect(model.merchantGroups.length, 1);
      final g = model.merchantGroups[0];
      
      expect(g.merchantId, 'r2');
      expect(g.merchantName, 'Another Res');
      expect(g.deliveryFee, 20.0);
      expect(g.taxes, 10.0);
      expect(g.items.length, 1);
      expect(g.items[0].menuItemId, 'm2');
      expect(g.items[0].unitPrice, 70.0);
      expect(g.items[0].quantity, 2);
    });
  });
}
