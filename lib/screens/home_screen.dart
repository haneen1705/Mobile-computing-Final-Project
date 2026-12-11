// OWNER: Person A
// Figma: "Home"
// This is a STARTER that proves the API, model, FutureBuilder, Retry and Hero work.
// TODO (Person A):
//  - Green header with greeting, location and search field (Stack + Container)
//  - "عروض اليوم" (Offers today) horizontal ListView
//  - "منتجات تناسب ذوقك" section title, then this grid
//  - Optional: ads banner and brands row
import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Kept in a variable so the API is called once, not on every rebuild.
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService.getProducts();
  }

  // Retry: start a new request and redraw.
  void _reload() {
    setState(() {
      _productsFuture = ApiService.getProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(onRetry: _reload);
          }
          final products = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                // Pass the product to Details through the route arguments
                onTap: () => Navigator.pushNamed(context, AppRoutes.details, arguments: product),
                onAdd: () {
                  CartService.add(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(AppStrings.addedToCart)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
