// One long scrolling page made of sections (each section is its own widget
// in lib/widgets/home/). Only the "products for you" list uses the API.

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import '../widgets/error_view.dart';
import '../widgets/home/ads_carousel.dart';
import '../widgets/home/brands_row.dart';
import '../widgets/home/home_greeting.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/section_title.dart';
import '../widgets/home/today_offers_section.dart';
import '../widgets/home/wave_background.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  // Kept in a variable so the API is called once, not on every rebuild.
  late Future<List<Product>> _productsFuture;

  // Empty = normal list; otherwise we are showing search results.
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService.getProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Called when the user presses search on the keyboard.
  /// Changing the Future inside setState makes the FutureBuilder load again.
  void _search(String text) {
    setState(() {
      _searchQuery = text.trim();
      _productsFuture = _searchQuery.isEmpty
          ? ApiService.getProducts()
          : ApiService.searchProducts(_searchQuery);
    });
  }

  // Retry: run the same request again.
  void _reload() => _search(_searchQuery);

  void _openDetails(Product product) {
    // Pass the product to Details through the route arguments
    Navigator.pushNamed(context, AppRoutes.details, arguments: product);
  }

  void _addToCart(Product product) {
    CartService.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppStrings.addedToCart),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeHeader(searchController: _searchController, onSearch: _search),
            const TodayOffersSection(),
            const SizedBox(height: 24),
            const AdsCarousel(),
            const SizedBox(height: 24),
            const BrandsRow(),
            const SizedBox(height: 16),
            _buildProductsSection(),
            // Room so the floating cart button does not cover the last items
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }

  /// A transparent AppBar holding the greeting and the address.
  /// When the page scrolls under it, it turns green so the white text
  /// stays readable (WidgetState.scrolledUnder).
  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      // primary: false = ignore the status bar padding, so the greeting sits
      // at the same place on every device (48px from the top).
      primary: false,
      toolbarHeight: 118,
      centerTitle: false,
      titleSpacing: 20,
      title: const Padding(
        padding: EdgeInsets.only(top: 48, bottom: 16),
        child: HomeGreeting(),
      ),
      backgroundColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.scrolledUnder)
            ? AppColors.primary
            : Colors.transparent,
      ),
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      elevation: 0,
      scrolledUnderElevation: 2,
    );
  }

  /// "منتجات تناسب ذوقك" on a light green wavy background.
  Widget _buildProductsSection() {
    return ClipPath(
      clipper: const WaveClipper(),
      child: Container(
        color: AppColors.primaryLight,
        padding: const EdgeInsets.only(top: 40, bottom: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              title: _searchQuery.isEmpty
                  ? 'منتجات تناسب ذوقك'
                  : 'نتائج البحث عن "$_searchQuery"',
            ),
            const SizedBox(height: 16),
            SizedBox(
              // card height + a little room for its shadow
              height: ProductCard.height + 8,
              child: FutureBuilder<List<Product>>(
                future: _productsFuture,
                builder: (context, snapshot) {
                  // 1) Still waiting for the API
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  // 2) Something failed (no internet...) -> message + Retry
                  if (snapshot.hasError) {
                    return ErrorView(onRetry: _reload);
                  }
                  // 3) We have the data
                  final products = snapshot.data!;
                  if (products.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا توجد منتجات بهذا الاسم',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    itemCount: products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        onTap: () => _openDetails(product),
                        onAdd: () => _addToCart(product),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
