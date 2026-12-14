import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// One shared cart (and favorites list) for the whole app.
/// Product details adds to it, the Cart screen reads it.
/// Because it is static, every screen sees the same list.
///
/// Change the cart only through the methods below (add, increase, decrease,
/// remove, clear): each one tells [changes], so every product card and screen
/// that listens to it redraws with the new quantity or favorite state.
class CartService {
  static final List<CartItem> items = [];
  static final Set<int> favoriteIds = {};
  static final Map<int, Product> favoriteProducts = {};

  /// A counter that goes up after every cart or favorite change.
  /// Listen to it with ValueListenableBuilder, or addListener in initState
  /// (and removeListener in dispose), to redraw when the shared state changes.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static void _notify() => changes.value++;

  static void add(Product product, {int quantity = 1}) {
    final item = _find(product);
    if (item != null) {
      item.quantity += quantity;
    } else {
      items.add(CartItem(product: product, quantity: quantity));
    }
    _notify();
  }

  /// The "+" of the quantity counter.
  static void increase(Product product) => add(product);

  /// The "-" of the quantity counter. At 1 it removes the product.
  static void decrease(Product product) {
    final item = _find(product);
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      items.remove(item);
    }
    _notify();
  }

  static void remove(Product product) {
    items.removeWhere((item) => item.product.id == product.id);
    _notify();
  }

  static void clear() {
    items.clear();
    _notify();
  }

  /// How many of this product are in the cart (0 if none).
  static int quantityOf(Product product) => _find(product)?.quantity ?? 0;

  static int get count => items.fold(0, (sum, item) => sum + item.quantity);

  static double get total => items.fold(0, (sum, item) => sum + item.total);

  static bool isFavorite(Product product) => favoriteIds.contains(product.id);

  static void toggleFavorite(Product product) {
    if (!favoriteIds.remove(product.id)) {
      favoriteIds.add(product.id);
      favoriteProducts[product.id] = product;
    } else {
      favoriteProducts.remove(product.id);
    }
    _notify();
  }

  static CartItem? _find(Product product) {
    for (final item in items) {
      if (item.product.id == product.id) return item;
    }
    return null;
  }
}
