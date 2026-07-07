// lib/models/spa_service.dart
class SpaService {
  final String id;
  final String name;
  final String description;
  final String price;
  final int durationMinutes;

  SpaService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
  });

  factory SpaService.fromMap(String id, Map<String, dynamic> data) {
    return SpaService(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: data['price']?.toString() ?? '0',
      durationMinutes: int.tryParse(data['durationMinutes']?.toString() ?? '30') ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'durationMinutes': durationMinutes,
    };
  }
}