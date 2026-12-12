import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/product.dart';

/// All calls to the API live here, so screens never build URLs themselves.
/// Each method throws an Exception when something fails; the FutureBuilder
/// in the screen catches it (snapshot.hasError) and shows ErrorView with Retry.
class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  /// Products for the Home grid.
  static Future<List<Product>> getProducts({int limit = 30}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products?limit=$limit'),
    );
    return _parseProducts(response);
  }

  /// Products of one category, e.g. 'groceries'.
  static Future<List<Product>> getProductsByCategory(String slug) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/category/$slug'),
    );
    return _parseProducts(response);
  }

  /// Products for one of our category cards (see AppCategories).
  ///  1. localProducts set: return them (no internet needed)
  ///  2. load every slug at the same time (Future.wait) and put the lists
  ///     together, e.g. skin-care + beauty for عناية وتجميل
  ///  3. productIds set: keep only those products
  static Future<List<Product>> getProductsForCategory(Category category) async {
    if (category.localProducts.isNotEmpty) {
      return category.localProducts;
    }
    final lists = await Future.wait(
      category.apiSlugs.map((slug) => getProductsByCategory(slug)),
    );
    var products = lists.expand((list) => list).toList();
    if (category.productIds.isNotEmpty) {
      products = products
          .where((product) => category.productIds.contains(product.id))
          .toList();
    }
    return products;
  }

  /// Search by name, e.g. searchProducts('bread').
  static Future<List<Product>> searchProducts(String query) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/products/search?q=${Uri.encodeQueryComponent(query)}',
      ),
    );
    return _parseProducts(response);
  }

  /// One product by id.
  static Future<Product> getProduct(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/products/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load product ($id)');
    }
    return Product.fromJson(jsonDecode(response.body));
  }

  /// All categories for the Categories grid.
  static Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/products/categories'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }
    final List data = jsonDecode(response.body);
    return data.map((json) => Category.fromJson(json)).toList();
  }

  /// The product endpoints answer {"products": [...], "total": ...}.
  static List<Product> _parseProducts(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Failed to load products');
    }
    final Map<String, dynamic> data = jsonDecode(response.body);
    final List productsJson = data['products'];
    return productsJson.map((json) => Product.fromJson(json)).toList();
  }
}
