/// مندوب زى ما بييجى من الـAPI.
class Courier {
  final String id;
  final String name;
  final String? phone;
  final bool active;

  const Courier({required this.id, required this.name, this.phone, this.active = true});

  factory Courier.fromJson(Map<String, dynamic> j) => Courier(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        phone: j['phone']?.toString(),
        active: j['is_active'] != false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'is_active': active,
      };
}
