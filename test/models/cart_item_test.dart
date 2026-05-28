import 'package:flutter_test/flutter_test.dart';
import 'package:luxe_fashion_store/models/cart_item.dart';

void main() {
  group('CartItem', () {
    test('calculates totalPrice correctly', () {
      const item = CartItem(
        productId: 'prod_1',
        name: 'Structured blazer',
        imageUrl: 'gs://bucket/products/blazer.jpg',
        price: 80,
        quantity: 3,
        categoryId: 'jackets',
      );

      expect(item.totalPrice, 240);
    });

    test('serializes and deserializes correctly', () {
      const item = CartItem(
        productId: 'prod_2',
        name: 'Wide leg pants',
        imageUrl: 'https://example.com/pants.jpg',
        price: 55.5,
        quantity: 2,
        categoryId: 'bottoms',
      );

      final map = item.toMap();
      final restored = CartItem.fromMap(map);

      expect(restored.productId, item.productId);
      expect(restored.name, item.name);
      expect(restored.imageUrl, item.imageUrl);
      expect(restored.price, item.price);
      expect(restored.quantity, item.quantity);
      expect(restored.categoryId, item.categoryId);
    });
  });
}
