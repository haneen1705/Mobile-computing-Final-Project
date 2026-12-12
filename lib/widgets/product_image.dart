import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shows a product picture from the internet (API products) or from the
/// assets folder (the fixed "عروض اليوم" offers, whose path starts with
/// "assets/"). Use it anywhere a product image is shown (Cart, Details...).
class ProductImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.path,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: fit);
    }
    return Image.network(
      path,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.image_not_supported, color: AppColors.textHint),
    );
  }
}
