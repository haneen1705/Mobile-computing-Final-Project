// OWNER: Person B
// Figma: "product details". Receives a Product through AppRoutes.details.
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_categories.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/price_text.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  // The local bakery model lists only the front image. Its other views
  // are already bundled with the project.
  static const _richBakeViews = [
    'assets/images/products/bread_1.png',
    'assets/images/products/bread_2.png',
    'assets/images/products/bread_3.png',
    'assets/images/products/bread_4.png',
  ];

  int _selectedImage = 0;
  int _quantity = 0;
  late Future<List<Product>> _similarProductsFuture;
  bool _similarFutureInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_similarFutureInitialized) {
      final product = ModalRoute.of(context)!.settings.arguments as Product;
      _similarProductsFuture = _loadSimilar(product);
      _similarFutureInitialized = true;
    }
  }

  Future<List<Product>> _loadSimilar(Product product) async {
    final local = AppCategories.all
        .expand((category) => category.localProducts)
        .where((item) => item.category == product.category)
        .toList();
    if (local.any((item) => item.id == product.id)) return local;
    return ApiService.getProductsByCategory(product.category);
  }

  List<String> _imagesFor(Product product) {
    final images = <String>{
      if (product.thumbnail.isNotEmpty) product.thumbnail,
      if (product.thumbnail == _richBakeViews.first) ..._richBakeViews,
      ...product.images.where((image) => image.isNotEmpty),
    };
    return images.toList();
  }

  void _addToCart(Product product) {
    if (_quantity == 0) {
      Navigator.pushNamed(context, AppRoutes.cart);
      return;
    }
    CartService.add(product, quantity: _quantity);
    setState(() => _quantity = 0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.addedToCart),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _addSimilarProduct(Product product) {
    CartService.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.addedToCart),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    final images = _imagesFor(product);
    final selectedIndex = images.isEmpty || _selectedImage >= images.length
        ? 0
        : _selectedImage;
    final selectedImage = images.isEmpty
        ? product.thumbnail
        : images[selectedIndex];

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 367 + MediaQuery.paddingOf(context).top,
            color: AppColors.primarySoft,
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 20,
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
                      child: ValueListenableBuilder<int>(
                        valueListenable: CartService.changes,
                        builder: (context, _, child) => IconButton(
                          tooltip: 'المفضلة',
                          onPressed: () => CartService.toggleFavorite(product),
                          icon: CartService.isFavorite(product)
                              ? const Icon(
                                  Icons.favorite,
                                  color: AppColors.error,
                                )
                              : Image.asset(
                                  'assets/images/icons/heart.png',
                                  width: 24,
                                ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    top: 20,
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'رجوع',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.chevron_left, size: 30),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    top: 98,
                    bottom: 24,
                    width: 48,
                    child: ListView.separated(
                      itemCount: images.length,
                      separatorBuilder: (_, index) => const SizedBox(height: 7),
                      itemBuilder: (context, index) => GestureDetector(
                        onTap: () => setState(() => _selectedImage = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 48,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: index == selectedIndex
                                ? AppColors.white
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: index == selectedIndex
                                  ? AppColors.primary
                                  : Colors.transparent,
                            ),
                          ),
                          child: ProductImage(path: images[index]),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 72,
                    right: 20,
                    top: 38,
                    bottom: 8,
                    child: Hero(
                      tag: product.heroTag,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: SizedBox.expand(
                          key: ValueKey(selectedImage),
                          child: ProductImage(
                            path: selectedImage,
                            fit: _richBakeViews.take(3).contains(selectedImage)
                                ? BoxFit.cover
                                : BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        product.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (product.inStock)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'متاح',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'غير متوفر',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (int i = 0; i < 5; i++)
                      Image.asset(
                        'assets/images/icons/Star.png',
                        width: 18,
                        height: 18,
                        color: i < product.rating.round()
                            ? null
                            : AppColors.border,
                      ),
                    const SizedBox(width: 8),
                    Text(product.rating.toStringAsFixed(1)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: PriceText(
                          price: product.price,
                          oldPrice: product.discountPercentage > 0
                              ? product.oldPrice
                              : null,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    if (product.discountPercentage > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'خصم ${product.discountPercentage.round()}%',
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (product.brand.toLowerCase().contains('rich bake') ||
                    product.brand.startsWith('ريتش باك')) ...[
                  const Text('بلد المنشأ : مصر'),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text(
                        'العلامة التجارية:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 24),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Image.asset(
                          'assets/images/brands/brand_5.png',
                          semanticLabel: product.brand,
                        ),
                      ),
                    ],
                  ),
                ] else if (product.brand.isNotEmpty)
                  Text(
                    'العلامة التجارية: ${product.brand}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                const SizedBox(height: 16),
                const Text(
                  'تفاصيل المنتج',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.7,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'منتجات مشابهة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: ProductCard.gridHeight + 8,
                  child: FutureBuilder<List<Product>>(
                    future: _similarProductsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const LoadingView();
                      }
                      if (snapshot.hasError) {
                        return ErrorView(
                          onRetry: () => setState(() {
                            _similarProductsFuture = _loadSimilar(product);
                          }),
                        );
                      }

                      final products = (snapshot.data ?? <Product>[])
                          .where((item) => item.id != product.id)
                          .take(10)
                          .toList();
                      if (products.isEmpty) {
                        return const Center(
                          child: Text(
                            'لا توجد منتجات مشابهة حاليًا',
                            style: TextStyle(color: AppColors.textTertiary),
                          ),
                        );
                      }

                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final similar = products[index];
                          return SizedBox(
                            width: ProductCard.gridWidth,
                            child: ProductCard(
                              product: similar,
                              useHero: false,
                              fill: true,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.details,
                                arguments: similar,
                              ),
                              onAdd: similar.inStock
                                  ? () => _addSimilarProduct(similar)
                                  : null,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: product.inStock || _quantity == 0
                      ? () => _addToCart(product)
                      : null,
                  icon: Image.asset(
                    'assets/images/icons/shopping-cart.png',
                    width: 22,
                  ),
                  label: Text(
                    _quantity == 0 ? 'اذهب إلى السلة' : AppStrings.addToCart,
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              QuantityStepper(
                quantity: _quantity,
                onIncrease: () {
                  if (_quantity + CartService.quantityOf(product) <
                      product.stock) {
                    setState(() => _quantity++);
                  }
                },
                onDecrease: () {
                  if (_quantity > 0) setState(() => _quantity--);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
