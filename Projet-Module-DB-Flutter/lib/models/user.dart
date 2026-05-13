class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final bool isVerified;
  final String? address;
  final String? city;
  final String? country;
  final String? phone;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isVerified = false,
    this.address,
    this.city,
    this.country,
    this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      isVerified: json['isVerified'] ?? false,
      address: json['address'],
      city: json['city'],
      country: json['country'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'isVerified': isVerified,
      'address': address,
      'city': city,
      'country': country,
      'phone': phone,
    };
  }
}
