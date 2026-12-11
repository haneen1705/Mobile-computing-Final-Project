// OWNER: Person B
// Figma: "product details"
// Opened from a ProductCard with the Product as the route argument.
// TODO (Person B):
//  - Image thumbnails (product.images); tapping one changes the big image with AnimatedSwitcher
//  - Favorite heart button (CartService.toggleFavorite + setState)
//  - In stock badge, rating stars, price with discount, brand, description
//  - Quantity counter + "أضف إلى السلة" button -> CartService.add + SnackBar
//  - "منتجات مشابهة" (similar products): FutureBuilder with getProductsByCategory(product.category)
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/product.dart';
import '../widgets/price_text.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    // Read the product sent with pushNamed(..., arguments: product)
    final product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            // Same tag as the ProductCard -> Hero animation
            child: Hero(
              tag: product.heroTag,
              child: Image.network(product.thumbnail, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PriceText(price: product.price, oldPrice: product.oldPrice, fontSize: 20),
          ),
          const SizedBox(height: 12),
          Text(product.description, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
