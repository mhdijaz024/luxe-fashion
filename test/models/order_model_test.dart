import 'package:flutter_test/flutter_test.dart';
import 'package:luxe_fashion_store/models/cart_item.dart';
import 'package:luxe_fashion_store/models/delivery_details.dart';
import 'package:luxe_fashion_store/models/order_model.dart';

void main() {
  group('OrderModel', () {
    test('restores nested items and delivery details from map', () {
      final order = OrderModel.fromMap(
        {
          'userId': 'user_001',
          'items': [
            const CartItem(
              productId: 'dress_01',
              name: 'Satin Dress',
              imageUrl: 'gs://bucket/products/dress.jpg',
              price: 120,
              quantity: 1,
              categoryId: 'dresses',
            ).toMap(),
          ],
          'subtotal': 120,
          'deliveryFee': 9.99,
          'total': 129.99,
          'status': 'Processing',
          'deliveryDetails': const DeliveryDetails(
            fullName: 'Lara Smith',
            phone: '123456789',
            addressLine1: '22 Palm Grove',
            city: 'Colombo',
            postalCode: '00300',
            notes: 'Leave at gate',
          ).toMap(),
        },
        'order_001',
      );

      expect(order.id, 'order_001');
      expect(order.userId, 'user_001');
      expect(order.items, hasLength(1));
      expect(order.items.first.name, 'Satin Dress');
      expect(order.deliveryDetails.city, 'Colombo');
      expect(order.total, 129.99);
    });
  });
}
