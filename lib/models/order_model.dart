import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_item.dart';
import 'delivery_details.dart';

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.deliveryDetails,
    this.createdAt,
  });

  final String id;
  final String userId;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String status;
  final DeliveryDetails deliveryDetails;
  final DateTime? createdAt;

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    final timestamp = map['createdAt'];
    final rawItems = map['items'] as List<dynamic>? ?? <dynamic>[];
    final rawSubtotal = map['subtotal'];
    final rawDeliveryFee = map['deliveryFee'];
    final rawTotal = map['total'];

    return OrderModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      items: rawItems
          .map((item) => CartItem.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(),
      subtotal: rawSubtotal is num
          ? rawSubtotal.toDouble()
          : double.tryParse(rawSubtotal?.toString() ?? '0') ?? 0,
      deliveryFee: rawDeliveryFee is num
          ? rawDeliveryFee.toDouble()
          : double.tryParse(rawDeliveryFee?.toString() ?? '0') ?? 0,
      total: rawTotal is num
          ? rawTotal.toDouble()
          : double.tryParse(rawTotal?.toString() ?? '0') ?? 0,
      status: map['status'] as String? ?? 'Processing',
      deliveryDetails: DeliveryDetails.fromMap(
        Map<String, dynamic>.from(map['deliveryDetails'] as Map? ?? {}),
      ),
      createdAt: _readDateTime(timestamp),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'status': status,
      'deliveryDetails': deliveryDetails.toMap(),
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
