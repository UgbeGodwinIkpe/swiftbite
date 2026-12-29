
class OrderItem {
  final String name;
  final int quantity;
  final double price;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name']?.toString() ?? '',
      quantity: _parseInt(json['quantity']),
      price: _parseDouble(json['price']),
    );
  }
}

int _parseInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

class OrderModel {
  final String id;
  final String customerName;
  final String phone;
  final String address;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',

      items: (json['items'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => OrderItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),

      subtotal: _parseDouble(json['subtotal']),
      deliveryFee: _parseDouble(json['deliveryFee']),
      total: _parseDouble(json['total']),

      paymentMethod:
          json['paymentMethod']?.toString() ?? 'Not specified',

      paymentStatus:
          json['paymentStatus']?.toString() ?? 'Pending',

      orderStatus:
          json['orderStatus']?.toString() ?? 'Pending',

      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
