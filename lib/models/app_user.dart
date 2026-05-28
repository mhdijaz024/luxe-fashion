import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.address,
    this.photoUrl,
    this.createdAt,
    this.addresses = const <String>[],
  });

  final String uid;
  final String email;
  final String name;
  final String phone;
  final String address;
  final String? photoUrl;
  final DateTime? createdAt;
  final List<String> addresses;

  AppUser copyWith({
    String? uid,
    String? email,
    String? name,
    String? phone,
    String? address,
    String? photoUrl,
    DateTime? createdAt,
    List<String>? addresses,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      addresses: addresses ?? this.addresses,
    );
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      uid: id,
      email: map['email'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      createdAt: _readDateTime(map['createdAt']),
      addresses: (map['addresses'] as List<dynamic>? ?? <dynamic>[])
          .map((value) => value.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'address': address,
      'photoUrl': photoUrl,
      'addresses': addresses,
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
