
class Restaurant {
  final String id;
  final String name;
  final String description;
  final String image;
  final double rating;
  final String deliveryTime;
  final double deliveryFee;
  final String category;
  final bool isOpen;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.category,
    required this.isOpen,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['_id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      deliveryTime: json['deliveryTime'] ?? '',
      deliveryFee: (json['deliveryFee'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      isOpen: json['isOpen'] ?? true,
    );
  }
}
