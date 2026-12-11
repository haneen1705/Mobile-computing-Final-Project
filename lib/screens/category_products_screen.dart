// OWNER: Person A
// Opened from Categories with a Category as the route argument.
// TODO (Person A):
//  - FutureBuilder with ApiService.getProductsByCategory(category.slug)
//  - GridView of ProductCard (same as Home), tap opens AppRoutes.details
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../widgets/coming_soon.dart';

class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({super.key});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  @override
  Widget build(BuildContext context) {
    // Read the category sent with pushNamed(..., arguments: category)
    final category = ModalRoute.of(context)!.settings.arguments as Category;

    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: const ComingSoon(screenName: 'منتجات الفئة', owner: 'Person A'),
    );
  }
}
