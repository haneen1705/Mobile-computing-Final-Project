/// One product from https://dummyjson.com/products
class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;

  // const: lets us write fixed products in code (see AppCategories)
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
  });

  /// Builds a Product from the JSON map the API returns.
  /// Numbers use (as num).toDouble() because the API sometimes sends 5 and sometimes 5.0.
  /// Some products have no brand, so it falls back to ''.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      brand: json['brand'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      images: List<String>.from(json['images'] ?? []),
    );
  }

  /// Price before the discount (the crossed-out price in Figma).
  double get oldPrice => price / (1 - discountPercentage / 100);

  bool get inStock => stock > 0;

  /// The same tag must be used on the Home card and the Details image
  /// for the Hero animation to work.
  String get heroTag => 'product-$id';
}
