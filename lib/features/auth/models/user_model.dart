class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.position,
  });

  final String id;
  final String name;
  final String email;
  final String? position;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: '${json['id'] ?? ''}',
      name: json['name'] as String? ?? json['email'] as String? ?? '',
      email: json['email'] as String? ?? '',
      position: json['position'] as String? ?? json['jabatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'position': position};
  }
}
