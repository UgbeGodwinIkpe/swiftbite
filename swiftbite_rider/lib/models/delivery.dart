class Delivery {
  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String orderStatus;
  final double total;
  final String restaurantName;
  final List<dynamic> items;

  Delivery({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.orderStatus,
    required this.total,
    required this.restaurantName,
    required this.items,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json['_id']?.toString() ?? '',
      customerName: json['customerName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      orderStatus: json['orderStatus'] ?? 'Pending',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      restaurantName: json['restaurant'] is Map
          ? json['restaurant']['name'] ?? ''
          : '',
      items: json['items'] ?? [],
    );
  }
}