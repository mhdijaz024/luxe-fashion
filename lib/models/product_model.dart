import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.isFeatured,
    this.stock = 25,
    this.createdAt,
  });

  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final String categoryId;
  final String categoryName;
  final bool isFeatured;
  final int stock;
  final DateTime? createdAt;

  bool get isInStock => stock > 0;

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    final rawPrice = map['price'];
    final rawStock = map['stock'];

    return ProductModel(
      id: id,
      name: map['name'] as String? ?? '',
      price: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse(rawPrice?.toString() ?? '0') ?? 0,
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? '',
      isFeatured: map['isFeatured'] as bool? ?? false,
      stock: rawStock is num
          ? rawStock.toInt()
          : int.tryParse(rawStock?.toString() ?? '0') ?? 0,
      createdAt: _readDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'isFeatured': isFeatured,
      'stock': stock,
      'searchKey': name.toLowerCase(),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }
}
