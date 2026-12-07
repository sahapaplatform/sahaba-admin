/// طلب زى ما بييجى من الـAPI: الحالة والإجمالى وميعاد الإنشاء.
class Order {
  final String id;
  final String? restaurantId;
  final String status;
  final double total;
  final String? customerPhone;
  final DateTime? createdAt;

  const Order({
    required this.id,
    this.restaurantId,
    this.status = '',
    this.total = 0,
    this.customerPhone,
    this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: '${j['id'] ?? ''}',
        restaurantId: j['restaurant_id']?.toString(),
        status: '${j['status'] ?? ''}',
        total: (j['total'] as num?)?.toDouble() ?? 0,
        customerPhone: j['customer_phone']?.toString(),
        createdAt: DateTime.tryParse('${j['created_at'] ?? ''}'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurant_id': restaurantId,
        'status': status,
        'total': total,
        'customer_phone': customerPhone,
        'created_at': createdAt?.toIso8601String(),
      };
}
