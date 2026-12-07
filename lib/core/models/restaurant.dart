/// متجر زى ما بييجى من الـAPI. الحقول اللى الشاشات بتستخدمها بس.
class Restaurant {
  final String id;
  final String name;
  final String? shortNo;
  final String? phone;
  final bool active;

  const Restaurant({
    required this.id,
    required this.name,
    this.shortNo,
    this.phone,
    this.active = true,
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) => Restaurant(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        shortNo: j['short_no']?.toString(),
        phone: j['phone']?.toString(),
        active: j['is_active'] != false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'short_no': shortNo,
        'phone': phone,
        'is_active': active,
      };
}
