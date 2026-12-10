class Product {
  final String id;
  final String name;
  final String category;
  final int pricePerDay;
  final List<String> sizes;
  final int stock;
  final String description;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerDay,
    required this.sizes,
    required this.stock,
    required this.description,
    required this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        pricePerDay: (json['pricePerDay'] as num).toInt(),
        sizes: List<String>.from(json['sizes'] as List),
        stock: (json['stock'] as num).toInt(),
        description: json['description'] as String,
        imageUrl: (json['imageUrl'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'pricePerDay': pricePerDay,
        'sizes': sizes,
        'stock': stock,
        'description': description,
        'imageUrl': imageUrl,
      };
}
