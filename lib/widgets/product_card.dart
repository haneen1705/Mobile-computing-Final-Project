import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/product.dart';
import 'price_text.dart';

/// The product card from Figma ("Prod card"), used on Home, Category products,
/// Details (similar products) and Cart ("Did you forget...?").
///
/// The image is wrapped in a Hero with product.heroTag, so opening Details
/// animates the image. onTap and onAdd are given by the screen that uses it.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  /// Set to false when the card is on a page that already has a Hero with
  /// the same product (e.g. "similar products" on Details), because two
  /// Heroes with the same tag on one page cause an error.
  final bool useHero;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAdd,
    this.useHero = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with a light green background
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: useHero
                      ? Hero(tag: product.heroTag, child: _buildImage())
                      : _buildImage(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              Text(
                product.brand.isEmpty ? product.category : product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: PriceText(price: product.price, oldPrice: product.oldPrice),
                    ),
                  ),
                  if (onAdd != null)
                    InkWell(
                      onTap: onAdd,
                      customBorder: const CircleBorder(),
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.add, color: AppColors.white, size: 20),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Image.network(
      product.thumbnail,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.image_not_supported, color: AppColors.textHint),
    );
  }
}
