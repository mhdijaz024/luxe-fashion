class DeliveryDetails {
  const DeliveryDetails({
    required this.fullName,
    required this.phone,
    required this.addressLine1,
    required this.city,
    required this.postalCode,
    required this.notes,
  });

  final String fullName;
  final String phone;
  final String addressLine1;
  final String city;
  final String postalCode;
  final String notes;

  String get fullAddress {
    final postal = postalCode.trim().isEmpty ? '' : ' $postalCode';
    return '$addressLine1, $city$postal';
  }

  factory DeliveryDetails.fromMap(Map<String, dynamic> map) {
    return DeliveryDetails(
      fullName: map['fullName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      addressLine1: map['addressLine1'] as String? ?? '',
      city: map['city'] as String? ?? '',
      postalCode: map['postalCode'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phone': phone,
      'addressLine1': addressLine1,
      'city': city,
      'postalCode': postalCode,
      'notes': notes,
    };
  }
}
