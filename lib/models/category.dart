import 'package:flutter/material.dart' show Color;

import 'product.dart';

/// One category card on the Categories screen.
///
/// The name, picture and color come from our Figma design (see
/// constants/app_categories.dart). The products come from:
///  - apiSlugs: dummyjson categories to load, e.g. ['skin-care', 'beauty']
///    (more than one slug = their products are shown together)
///  - productIds: when set, only these products are kept, e.g. only the
///    fruits and vegetables out of dummyjson's 'groceries'
///  - localProducts: fixed products written in code, for a category that
///    dummyjson does not have at all (bread)
class Category {
  final String name;
  final String image;
  final Color color;
  final List<String> apiSlugs;
  final List<int> productIds;
  final List<Product> localProducts;

  const Category({
    required this.name,
    this.image = '',
    this.color = const Color(0xFFE6EEEC),
    this.apiSlugs = const [],
    this.productIds = const [],
    this.localProducts = const [],
  });

  /// From https://dummyjson.com/products/categories
  /// Example: {"slug": "groceries", "name": "Groceries", "url": "..."}
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(name: json['name'] ?? '', apiSlugs: [json['slug'] ?? '']);
  }
}
