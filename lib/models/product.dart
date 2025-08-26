class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String unit;
  final ProductCategory category;
  final String? imageUrl;
  final bool isAvailable;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.unit,
    required this.category,
    this.imageUrl,
    this.isAvailable = true,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      unit: json['unit'],
      category: ProductCategory.values.firstWhere(
            (cat) => cat.toString().split('.').last == json['category'],
      ),
      imageUrl: json['imageUrl'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'unit': unit,
      'category': category.toString().split('.').last,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
    };
  }
}

enum ProductCategory { legumes, poisson, viande }