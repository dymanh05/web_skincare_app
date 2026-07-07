// lib/models/address.dart
class Address {
  final String id;
  final String name;
  final String phone;
  final String street;
  final String district;
  final String city;
  final bool isDefault;

  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.street,
    required this.district,
    required this.city,
    this.isDefault = false,
  });

  factory Address.fromMap(String id, Map<String, dynamic> data) {
    return Address(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      street: data['street'] ?? '',
      district: data['district'] ?? '',
      city: data['city'] ?? '',
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'street': street,
      'district': district,
      'city': city,
      'isDefault': isDefault,
    };
  }

  String get fullAddress => '$street, $district, $city';
}