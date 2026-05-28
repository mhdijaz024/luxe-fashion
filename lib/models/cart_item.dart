class CartItem {
  const CartItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.categoryId,
  });

  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String categoryId;

  double get totalPrice => price * quantity;

  CartItem copyWith({
    String? productId,
    String? name,
    String? imageUrl,
    double? price,
    int? quantity,
    String? categoryId,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    final rawPrice = map['price'];
    final rawQuantity = map['quantity'];

    return CartItem(
      productId: map['productId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      price: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse(rawPrice?.toString() ?? '0') ?? 0,
      quantity: rawQuantity is num
          ? rawQuantity.toInt()
          : int.tryParse(rawQuantity?.toString() ?? '1') ?? 1,
      categoryId: map['categoryId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'categoryId': categoryId,
    };
  }
}
