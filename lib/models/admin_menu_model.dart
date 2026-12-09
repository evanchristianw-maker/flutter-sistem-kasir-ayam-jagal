class AdminMenuModel {
  final int id;
  final String name;
  final String description;
  final String category;
  final double price;
  final bool status;
  final String image;

  const AdminMenuModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.status,
    required this.image,
  });

  // Mengubah respons JSON Laravel menjadi model Menu Admin.
  factory AdminMenuModel.fromJson(Map<String, dynamic> json) {
    return AdminMenuModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      status: json['status'] == true || json['status'] == 1,
      image: json['image']?.toString() ?? '',
    );
  }
}
