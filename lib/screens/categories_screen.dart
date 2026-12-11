// OWNER: Person A
// Figma: "Categories"
// TODO (Person A):
//  - FutureBuilder with ApiService.getCategories(), LoadingView, ErrorView + Retry
//  - GridView with 3 columns of category cards
//  - Search field at the top
//  - Tap: Navigator.pushNamed(context, AppRoutes.categoryProducts, arguments: category)
import 'package:flutter/material.dart';

import '../widgets/coming_soon.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الفئات')),
      body: const ComingSoon(screenName: 'الفئات', owner: 'Person A'),
    );
  }
}
