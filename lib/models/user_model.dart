class UserModel {
  final int id;
  final String username;
  final String namaLengkap;
  final String role;

  const UserModel({
    required this.id,
    required this.username,
    required this.namaLengkap,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.parse(json['id'].toString()),
      username: json['username'] as String,
      namaLengkap: json['nama_lengkap'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'nama_lengkap': namaLengkap,
    'role': role,
  };

  bool get isAdmin => role == 'admin';
  bool get isKasir => role == 'kasir';
}
