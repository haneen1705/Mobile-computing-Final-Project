import 'package:flutter_test/flutter_test.dart';

import 'package:zad_store/models/product.dart';

void main() {
  test('Product.fromJson reads the dummyjson fields', () {
    final product = Product.fromJson({
      'id': 1,
      'title': 'Bread',
      'description': 'Fresh bread',
      'category': 'groceries',
      'price': 15,
      'discountPercentage': 25,
      'rating': 4.9,
      'stock': 10,
      'thumbnail': 'https://example.com/bread.png',
      'images': ['https://example.com/bread.png'],
    });

    expect(product.price, 15.0);
    expect(product.brand, '');
    expect(product.inStock, true);
    expect(product.oldPrice, 20.0);
    expect(product.heroTag, 'product-1');
  });
}
