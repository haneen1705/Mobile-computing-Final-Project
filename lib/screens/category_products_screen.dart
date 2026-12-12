import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';

/// How the products can be sorted (chosen in the filter BottomSheet).
enum ProductSort { none, priceLowToHigh, priceHighToLow, rating }

/// Products of one category (Figma "Category products").
/// Opened from Categories with pushNamed(..., arguments: category).
///
///  - AppBar: category name + round back button
///  - SearchField: filters the loaded products while typing
///  - TabBar: الكل / العروض / الأعلى تقييماً, plus a filter button that opens
///    a BottomSheet to sort by price or rating
///  - FutureBuilder: LoadingView, ErrorView with Retry, then a 2-column grid
class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({super.key});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  late Category _category;
  late Future<List<Product>> _productsFuture;
  bool _started = false;

  String _query = '';
  ProductSort _sort = ProductSort.none;

  static const _tabs = ['الكل', 'العروض', 'الأعلى تقييماً'];

  // The route arguments are read here (not in initState) because
  // ModalRoute.of(context) needs the context to be ready.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _category = ModalRoute.of(context)!.settings.arguments as Category;
      _productsFuture = ApiService.getProductsForCategory(_category);
      _started = true;
    }
  }

  void _reload() {
    setState(() {
      _productsFuture = ApiService.getProductsForCategory(_category);
    });
  }

  /// The products of one tab, after the search and the sort.
  List<Product> _productsForTab(List<Product> all, int tab) {
    var list = all
        .where((p) => p.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    if (tab == 1) list = list.where((p) => p.discountPercentage >= 10).toList();
    if (tab == 2) list = list.where((p) => p.rating >= 4).toList();

    switch (_sort) {
      case ProductSort.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSort.none:
        break;
    }
    return list;
  }

  Future<void> _openSortSheet() async {
    // The sheet closes with Navigator.pop(context, choice); we get it here
    final choice = await showModalBottomSheet<ProductSort>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _SortSheet(selected: _sort),
    );
    if (choice != null) setState(() => _sort = choice);
  }

  void _addToCart(Product product) {
    CartService.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تمت إضافة ${product.title} إلى السلة'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.white,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          toolbarHeight: 64,
          title: Text(
            _category.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          // "leading" is at the start of the AppBar = the right side in Arabic
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 20),
            child: Center(
              child: Material(
                color: AppColors.surfaceGrey,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    // _new icons point the right way in RTL by themselves
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SearchField(
                onChanged: (text) => setState(() => _query = text.trim()),
              ),
            ),
            _buildTabsRow(),
            Expanded(
              child: FutureBuilder<List<Product>>(
                future: _productsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snapshot.hasError) {
                    return ErrorView(onRetry: _reload);
                  }
                  final all = snapshot.data ?? [];
                  // One grid per tab; swiping left/right also changes tab
                  return TabBarView(
                    children: [
                      for (var tab = 0; tab < _tabs.length; tab++)
                        _buildGrid(_productsForTab(all, tab)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Filter button + the tabs, with a thin line under them (Figma).
  Widget _buildTabsRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.pattern)),
      ),
      child: Row(
        children: [
          Material(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(19),
            child: InkWell(
              borderRadius: BorderRadius.circular(19),
              onTap: _openSortSheet,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.tune,
                  size: 20,
                  // Green when a sort is active, so the user knows
                  color: _sort == ProductSort.none
                      ? AppColors.textPrimary
                      : AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              labelColor: AppColors.primaryMedium,
              unselectedLabelColor: AppColors.textHint,
              indicatorColor: AppColors.primaryMedium,
              indicatorSize: TabBarIndicatorSize.label,
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              tabs: [for (final title in _tabs) Tab(text: title, height: 40)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Product> products) {
    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'لا توجد منتجات هنا حالياً',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: ProductCard.gridWidth / ProductCard.gridHeight,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          fill: true,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.details,
            arguments: product,
          ),
          onAdd: () => _addToCart(product),
        );
      },
    );
  }
}

/// The sort options shown in the BottomSheet. Tapping one closes the sheet
/// and sends the choice back with Navigator.pop(context, value).
class _SortSheet extends StatelessWidget {
  final ProductSort selected;

  const _SortSheet({required this.selected});

  static const _options = {
    ProductSort.none: 'بدون ترتيب',
    ProductSort.priceLowToHigh: 'السعر: من الأقل للأعلى',
    ProductSort.priceHighToLow: 'السعر: من الأعلى للأقل',
    ProductSort.rating: 'الأعلى تقييماً',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'ترتيب المنتجات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final entry in _options.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.value, style: const TextStyle(fontSize: 16)),
                trailing: entry.key == selected
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : const Icon(
                        Icons.circle_outlined,
                        color: AppColors.border,
                      ),
                onTap: () => Navigator.pop(context, entry.key),
              ),
          ],
        ),
      ),
    );
  }
}
