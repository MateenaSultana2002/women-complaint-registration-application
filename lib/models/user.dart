class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String password; // Hashed password should be stored
  final DateTime createdAt;
  final String role; // 'user', 'admin', or 'handler'

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.password,
    DateTime? createdAt,
    this.role = 'user', // Default role is 'user'
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'createdAt': createdAt.toIso8601String(),
      'role': role,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      password: json['password'],
      createdAt: DateTime.parse(json['createdAt']),
      role: json['role'] ?? 'user',
    );
  }
}
