import 'package:flutter/material.dart';

import '../constants/app_categories.dart';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../models/category.dart';
import '../widgets/categories/category_card.dart';
import '../widgets/search_field.dart';

/// The Categories tab (Figma "Categories"): a title, a search field and a
/// GridView with 3 category cards per row.
///
/// The categories are a local list (AppCategories.all) with our own names
/// and pictures, so this screen needs no FutureBuilder. The products of a
/// category are loaded from the API on the next screen.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _query = '';

  // Only the categories whose name contains what the user typed
  List<Category> get _filtered => AppCategories.all
      .where((category) => category.name.contains(_query.trim()))
      .toList();

  void _openCategory(Category category) {
    // Pass the whole Category object to the next screen
    Navigator.pushNamed(
      context,
      AppRoutes.categoryProducts,
      arguments: category,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filtered;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'المنتجات',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SearchField(
              hint: 'ابحث عن فئة...',
              // setState on every letter: the grid below rebuilds filtered
              onChanged: (text) => setState(() => _query = text),
            ),
          ),
          Expanded(
            child: categories.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد فئة بهذا الاسم',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : GridView.builder(
                    // Bottom padding so the last row is not under the nav bar
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          // Figma card is 107 x 116
                          childAspectRatio: 107 / 116,
                        ),
                    itemBuilder: (context, index) => CategoryCard(
                      category: categories[index],
                      onTap: () => _openCategory(categories[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
