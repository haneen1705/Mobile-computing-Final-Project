import 'package:flutter/material.dart' show Color;

import '../models/category.dart';
import '../models/product.dart';

/// The category cards, in the same order as the Figma "Categories" frame
/// (the first one is at the top right, because the app is RTL).
///
/// dummyjson has few food categories: almost all food is in one big
/// 'groceries' category (ids 16-42). So each food card loads 'groceries'
/// and keeps only its own products by id (productIds), e.g. Milk (32) and
/// Eggs (23) for منتجات الألبان.
class AppCategories {
  // Card backgrounds from Figma (Bg/Card/1 ... 6)
  static const Color _green = Color(0xFFE6EEEC);
  static const Color _cream = Color(0xFFFFF9E8);
  static const Color _mint = Color(0xFFE8FBF0);
  static const Color _pink = Color(0xFFFFEBEA);
  static const Color _lemon = Color(0xFFFDFCEC);
  static const Color _lime = Color(0xFFF3FCEB);

  static const String _path = 'assets/images/categories';
  static const String _groceries = 'groceries';

  static const List<Category> all = [
    Category(
      name: 'المخبوزات',
      image: '$_path/bakery.png',
      color: _mint,
      localProducts: _breads, // dummyjson has no bread
    ),
    Category(
      name: 'منتجات الألبان',
      image: '$_path/dairy.png',
      color: _cream,
      apiSlugs: [_groceries],
      productIds: [32, 23], // Milk, Eggs
    ),
    Category(
      name: 'عناية وتجميل',
      image: '$_path/beauty.png',
      color: _green,
      apiSlugs: ['skin-care', 'beauty'],
    ),
    Category(
      name: 'سناكس وحلويات',
      image: '$_path/snacks.png',
      color: _lime,
      apiSlugs: [_groceries],
      productIds: [27, 28], // Honey Jar, Ice Cream
    ),
    Category(
      name: 'العصائر و المشروبات الغازية',
      image: '$_path/beverages.png',
      color: _lemon,
      apiSlugs: [_groceries],
      productIds: [29, 39, 42, 34], // Juice, Soft Drinks, Water, Nescafe
    ),
    Category(
      name: 'الخضار والفواكه',
      image: '$_path/veggies-fruits.png',
      color: _cream,
      apiSlugs: [_groceries],
      // Apple, Cucumber, Bell Pepper, Chili, Kiwi, Lemon, Mulberry,
      // Potatoes, Red Onions, Strawberry
      productIds: [16, 21, 25, 26, 30, 31, 33, 35, 37, 40],
    ),
    Category(
      name: 'مستلزمات التنظيف',
      image: '$_path/cleaning.png',
      color: _cream,
      apiSlugs: [_groceries, 'skin-care'],
      productIds: [41, 118], // Tissue Paper Box, Hand Soap
    ),
    Category(
      name: 'الحبوب',
      image: '$_path/grains.png',
      color: _pink,
      apiSlugs: [_groceries],
      productIds: [38, 36], // Rice, Protein Powder
    ),
    Category(
      name: 'المجمدات',
      image: '$_path/frozen.png',
      color: _green,
      apiSlugs: [_groceries],
      productIds: [28, 24, 17], // Ice Cream, Fish Steak, Beef Steak
    ),
    Category(
      name: 'الدواجن',
      image: '$_path/chicken.png',
      color: _cream,
      apiSlugs: [_groceries],
      productIds: [19, 23], // Chicken Meat, Eggs
    ),
    Category(
      name: 'الأسماك',
      image: '$_path/fish.png',
      color: _lime,
      apiSlugs: [_groceries],
      productIds: [24], // Fish Steak
    ),
    Category(
      name: 'اللحوم',
      image: '$_path/meat.png',
      color: _pink,
      apiSlugs: [_groceries],
      productIds: [17], // Beef Steak
    ),
    Category(
      name: 'المعلبات',
      image: '$_path/canned.png',
      color: _pink,
      apiSlugs: [_groceries],
      productIds: [20, 27, 34], // Cooking Oil, Honey Jar, Nescafe
    ),
    Category(
      name: 'مستلزمات الأطفال',
      image: '$_path/children.png',
      color: _green,
      apiSlugs: ['sports-accessories'],
      // Balls and a shuttlecock: toys for kids
      productIds: [137, 138, 140, 146, 147, 151, 153],
    ),
    Category(
      name: 'أدوات دراسية',
      image: '$_path/stationary.png',
      color: _mint,
      apiSlugs: ['tablets', 'laptops'],
    ),
    Category(
      name: 'مستلزمات الحيوانات الأليفة',
      image: '$_path/pets.png',
      color: _mint,
      apiSlugs: [_groceries],
      productIds: [18, 22], // Cat Food, Dog Food
    ),
    Category(
      name: 'الإلكترونيات والأجهزة المنزلية',
      image: '$_path/electronics.png',
      color: _cream,
      apiSlugs: ['smartphones', 'mobile-accessories'],
    ),
    Category(
      name: 'مستلزمات المنزل',
      image: '$_path/house-needs.png',
      color: _pink,
      apiSlugs: ['kitchen-accessories', 'home-decoration'],
    ),
  ];

  /// The breads from our Figma "Category products" frame, with the pictures
  /// in assets/images/products. Ids start at 2001 so they never clash with
  /// API products in the cart.
  static const List<Product> _breads = [
    Product(
      id: 2001,
      title: 'خبز توست الحبوب المتنوعة، ٢٠٠ جم',
      description: 'خبز توست طري من الحبوب المتنوعة، ٢٠ قطعة.',
      category: 'bakery',
      price: 15,
      discountPercentage: 31.8, // old price 22
      rating: 4.5,
      stock: 20,
      brand: 'ريتش باك، 20 قطعة',
      thumbnail: 'assets/images/products/bread_1.png',
      images: [],
    ),
    Product(
      id: 2002,
      title: 'خبز توست الحبوب المتنوعة، ٢٠٠ جم',
      description: 'خبز توست بني من الحبوب الكاملة، ٢٠ قطعة.',
      category: 'bakery',
      price: 20,
      discountPercentage: 37.5, // old price 32
      rating: 4.2,
      stock: 15,
      brand: '20 قطعة',
      thumbnail: 'assets/images/products/bread_type4.png',
      images: [],
    ),
    Product(
      id: 2003,
      title: 'خبز توست أبيض، ٢٠٠ جم',
      description: 'خبز توست أبيض كلاسيكي، ٢٠ قطعة.',
      category: 'bakery',
      price: 12,
      discountPercentage: 45.5, // old price 22
      rating: 4.0,
      stock: 30,
      brand: 'واندر، 20 قطعة',
      thumbnail: 'assets/images/products/bread_type3.png',
      images: [],
    ),
    Product(
      id: 2004,
      title: 'خبز توست الأبيض',
      description: 'خبز توست أبيض طري، ٢٠ قطعة.',
      category: 'bakery',
      price: 15,
      discountPercentage: 31.8, // old price 22
      rating: 4.7,
      stock: 25,
      brand: 'هوفيس، 20 قطعة',
      thumbnail: 'assets/images/products/bread_type2.png',
      images: [],
    ),
  ];
}
