class User {
  const User({
    required this.id,
    required this.email,
    required this.username,
    this.name,
  });

  final int id;
  final String email;
  final String username;
  final String? name;

  factory User.fromJson(Map<String, dynamic> json) {
    String? name;
    final rawName = json['name'];
    if (rawName is String) {
      name = rawName;
    } else if (rawName is Map<String, dynamic>) {
      final first = rawName['firstname'] as String? ?? '';
      final last = rawName['lastname'] as String? ?? '';
      final combined = '$first $last'.trim();
      name = combined.isEmpty ? null : combined;
    }

    return User(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      name: name,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'username': username,
        if (name != null) 'name': name,
      };
}
