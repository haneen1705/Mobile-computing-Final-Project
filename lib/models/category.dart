/// One category from https://dummyjson.com/products/categories
/// Example: {"slug": "groceries", "name": "Groceries", "url": "..."}
class Category {
  final String slug; // used in the URL: /products/category/<slug>
  final String name; // shown to the user

  Category({required this.slug, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
    );
  }
}
