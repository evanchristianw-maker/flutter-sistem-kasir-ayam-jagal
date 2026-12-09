class MenuModel {
  final int id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String image;

  MenuModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.image,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      price: _toDouble(json['price']),
      image: json['image'] ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }
}
