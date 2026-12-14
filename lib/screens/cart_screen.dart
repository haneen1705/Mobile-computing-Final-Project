// OWNER: Person B
// Figma: "Cart page". Reads and updates the shared CartService.
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../constants/app_categories.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import '../widgets/price_text.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Future<List<Product>>? _suggestions;
  String _deliverySlot = '14:30 - 15:00';
  Future<List<Product>> _loadSuggestions() async {
    final local = AppCategories.all.expand((c) => c.localProducts).toList();
    final remote = await ApiService.getProductsByCategory('groceries');
    return [...local, ...remote];
  }

  Future<void> _schedule() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'اختر وقت التوصيل',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              for (final slot in [
                '14:30 - 15:00',
                '15:00 - 15:30',
                '16:00 - 16:30',
              ])
                ListTile(
                  title: Text(slot, textDirection: TextDirection.ltr),
                  onTap: () => Navigator.pop(ctx, slot),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && choice != null) setState(() => _deliverySlot = choice);
  }

  Widget _delivery() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.primary300),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Image.asset('assets/images/icons/truck-deliver.png'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'وقت التوصيل',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'متوقع الوصول : $_deliverySlot',
                style: const TextStyle(color: AppColors.primary),
              ),
              TextButton(
                onPressed: _schedule,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: AppColors.textTertiary,
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'توصيل مجدول',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _recommendations() => SizedBox(
    height: ProductCard.gridHeight + 8,
    child: FutureBuilder<List<Product>>(
      future: _suggestions ??= _loadSuggestions(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(
            onRetry: () => setState(() {
              _suggestions = _loadSuggestions();
            }),
          );
        }
        final products = (snapshot.data ?? <Product>[])
            .where((p) => p.inStock && CartService.quantityOf(p) == 0)
            .take(8)
            .toList();
        if (products.isEmpty) {
          return const Center(child: Text('لا توجد اقتراحات حاليًا'));
        }
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: products.length,
          separatorBuilder: (_, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final p = products[index];
            return SizedBox(
              width: ProductCard.gridWidth,
              child: ProductCard(
                product: p,
                fill: true,
                useHero: false,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.details,
                  arguments: p,
                ),
                onAdd: () => CartService.add(p),
              ),
            );
          },
        );
      },
    ),
  );

  Future<bool> _confirmRemove(String productName) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل تريد حذف "$productName" من السلة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _removeItem(CartItem item) async {
    final confirmed = await _confirmRemove(item.product.title);
    if (!mounted || !confirmed) return;
    CartService.remove(item.product);
  }

  Future<void> _decreaseQuantity(CartItem item) async {
    if (item.quantity > 1) {
      CartService.decrease(item.product);
      return;
    }
    // Do not silently remove the last unit when the user taps minus.
    final confirmed = await _confirmRemove(item.product.title);
    if (!mounted || !confirmed) return;
    CartService.remove(item.product);
  }

  Future<void> _checkout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الطلب'),
        content: Text(
          'إجمالي طلبك ${CartService.total.toStringAsFixed(2)} ر.س.\n'
          'هذه عملية تجريبية؛ لا يوجد دفع أو إرسال طلب حقيقي.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('مراجعة السلة'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تأكيد تجريبي'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    CartService.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم إتمام الطلب التجريبي بنجاح'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: CartService.changes,
      builder: (context, _, child) {
        final items = List<CartItem>.from(CartService.items);
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 84,
            leadingWidth: 84,
            flexibleSpace: Stack(
              children: [
                Positioned(
                  left: -52,
                  top: -32,
                  child: Image.asset(
                    'assets/images/pattern/item_2.png',
                    width: 150,
                    opacity: const AlwaysStoppedAnimation(0.4),
                  ),
                ),
              ],
            ),
            title: const Text(
              'سلة التسوق',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            leading: IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.pop(context),
              icon: const CircleAvatar(
                backgroundColor: AppColors.surfaceGrey,
                child: Icon(Icons.chevron_left, color: AppColors.textPrimary),
              ),
            ),
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: items.isEmpty
                ? _buildEmptyState()
                : Column(
                    key: const ValueKey('cart-with-items'),
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                          children: [
                            _delivery(),
                            const SizedBox(height: 24),
                            const Text(
                              'منتجات السلة',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final item in items) ...[
                              _buildCartItem(item),
                              const Divider(color: AppColors.border),
                            ],
                            const SizedBox(height: 24),
                            const Text(
                              'هل نسيت شراء...؟',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _recommendations(),
                          ],
                        ),
                      ),
                      _buildSummary(),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      key: const ValueKey('empty-cart'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 52,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'السلة فارغة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'لم تضف أي منتجات إلى سلتك بعد',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 210,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.main,
                    (route) => false,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('تسوق الآن'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    final product = item.product;
    return GestureDetector(
      onLongPress: () => _removeItem(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceGrey),
              ),
              child: ProductImage(path: product.thumbnail),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PriceText(price: item.total, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            QuantityStepper(
              quantity: item.quantity,
              onIncrease: () {
                if (item.quantity < product.stock) {
                  CartService.increase(product);
                }
              },
              onDecrease: () => _decreaseQuantity(item),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الإجمالي',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'شامل الضريبة',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PriceText(price: CartService.total, fontSize: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _checkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: const StadiumBorder(),
                ),
                child: const Text('متابعة للدفع'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
