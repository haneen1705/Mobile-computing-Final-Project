import '../models/cart_item.dart';
import '../models/product.dart';

/// One shared cart (and favorites list) for the whole app.
/// Product details adds to it, the Cart screen reads it.
/// Because it is static, every screen sees the same list.
/// After changing it, call setState in your screen to redraw.
class CartService {
  static final List<CartItem> items = [];
  static final Set<int> favoriteIds = {};

  static void add(Product product, {int quantity = 1}) {
    for (final item in items) {
      if (item.product.id == product.id) {
        item.quantity += quantity;
        return;
      }
    }
    items.add(CartItem(product: product, quantity: quantity));
  }

  static void remove(Product product) {
    items.removeWhere((item) => item.product.id == product.id);
  }

  static void clear() => items.clear();

  static int get count => items.fold(0, (sum, item) => sum + item.quantity);

  static double get total => items.fold(0, (sum, item) => sum + item.total);

  static bool isFavorite(Product product) => favoriteIds.contains(product.id);

  static void toggleFavorite(Product product) {
    if (!favoriteIds.remove(product.id)) {
      favoriteIds.add(product.id);
    }
  }
}
