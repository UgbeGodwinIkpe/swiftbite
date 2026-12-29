
class Rider {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String role;

  Rider({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
  });

  factory Rider.fromJson(Map<String, dynamic> json) {
    return Rider(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      role: json['role'] ?? '',
    );
  }
}
