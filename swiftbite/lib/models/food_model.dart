
class Food {
  final String id;
  final String name;
  final String description;
  final String image;
  final double price;
  final String category;

  const Food({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.category,
  });

  // Convert Food into JSON for local storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'price': price,
      'category': category,
    };
  }

  // Restore Food from saved JSON.
  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      image: json['image'],
      price: (json['price'] as num).toDouble(),
      category: json['category'],
    );
  }
}
