class Order {
  final String orderId;
  final String productName;
  final int quantity;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final String country;
  final String name;
  final String address;
  final String city;
  final String phone;

  Order({
    required this.orderId,
    required this.productName,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.country,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'] ?? '',
      productName: json['product_name'] ?? 'Unknown Product',
      quantity: json['quantity'] ?? 0,
      totalPrice: (json['total_price'] is num)
          ? (json['total_price'] as num).toDouble()
          : 0.0,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      country: json['country'] ?? 'Unknown',
      name: json['customer_name'] ?? json['name'] ?? 'Guest',
      address: json['address'] ?? 'No Address',
      city: json['city'] ?? 'Unknown City',
      phone: json['phone'] ?? 'No Phone',
    );
  }
}
