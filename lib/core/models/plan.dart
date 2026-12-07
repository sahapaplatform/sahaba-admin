/// باقة/خطة اشتراك زى ما بتيجى من الـAPI.
class Plan {
  final String id;
  final String name;
  final int maxProducts;
  final double price;

  const Plan({required this.id, required this.name, this.maxProducts = 0, this.price = 0});

  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        maxProducts: (j['max_products'] as num?)?.toInt() ?? 0,
        price: (j['price'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'max_products': maxProducts,
        'price': price,
      };
}
