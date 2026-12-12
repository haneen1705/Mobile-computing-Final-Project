import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zad_store/constants/app_theme.dart';
import 'package:zad_store/models/product.dart';
import 'package:zad_store/constants/app_categories.dart';
import 'package:zad_store/screens/categories_screen.dart';
import 'package:zad_store/screens/category_products_screen.dart';
import 'package:zad_store/screens/main_shell.dart';
import 'package:zad_store/services/cart_service.dart';
import 'package:zad_store/widgets/home/today_offers_section.dart';
import 'package:zad_store/widgets/product_card.dart';

/// Loads the real El Messiri font, so text has the same height as on the
/// laptop (the default test font is smaller and hides overflows).
Future<void> loadElMessiri() async {
  final loader = FontLoader('ElMessiri');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/ElMessiri-$w.ttf'));
  }
  await loader.load();
}

Widget wrap(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: Center(child: child)),
      ),
    );

Future<void> pumpFrames(WidgetTester tester) async {
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await loadElMessiri();
  });

  testWidgets('offer cards: no overflow, + turns into the counter', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 800));
    await tester.pumpWidget(wrap(const TodayOffersSection()));
    await pumpFrames(tester);
    await tester.tap(find.byType(InkWell).first);
    await pumpFrames(tester);
    expect(find.text('1'), findsOneWidget);
    CartService.clear();
    await tester.pumpWidget(const SizedBox()); // stop the countdown timer
  });

  testWidgets('product card: no overflow while + turns into the counter', (tester) async {
    final product = Product(id: 1, title: 'Huggies baby wipes extra long name',
        description: '', category: 'groceries', price: 15, discountPercentage: 12,
        rating: 4, stock: 5, brand: 'Huggies', thumbnail: 'assets/images/products/mango.png',
        images: const []);
    await tester.pumpWidget(wrap(ProductCard(
        product: product, onTap: () {}, onAdd: () => CartService.add(product))));
    await pumpFrames(tester);
    await tester.tap(find.byType(InkWell).last);
    await pumpFrames(tester);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove));
    await pumpFrames(tester);
  });

  testWidgets('whole Home (API fails in tests -> error view): no overflow', (tester) async {
    for (final width in [360.0, 375.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: const Directionality(textDirection: TextDirection.rtl, child: MainShell()),
      ));
      await pumpFrames(tester);
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -2000));
      await pumpFrames(tester);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('categories grid: no overflow, search filters', (tester) async {
    for (final width in [360.0, 375.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: const Directionality(
            textDirection: TextDirection.rtl, child: CategoriesScreen()),
      ));
      await pumpFrames(tester);
      await tester.drag(find.byType(GridView), const Offset(0, -2000));
      await pumpFrames(tester);
    }
    await tester.enterText(find.byType(TextField), 'عناية');
    await pumpFrames(tester);
    expect(find.text('عناية وتجميل'), findsOneWidget);
    expect(find.text('المخبوزات'), findsNothing);
  });

  testWidgets('category products: error view + sort sheet, no overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 800));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: RouteSettings(arguments: AppCategories.all[2]),
        builder: (_) => const CategoryProductsScreen(),
      ),
    ));
    for (int i = 0; i < 20; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.tune));
    await pumpFrames(tester);
    expect(find.text('ترتيب المنتجات'), findsOneWidget);
  });

  testWidgets('grid product card: no overflow, 2-line name + counter', (tester) async {
    final product = Product(id: 2, title: 'خبز توست الحبوب المتنوعة ٢٠٠ جرام اسم طويل',
        description: '', category: 'groceries', price: 1899.99, discountPercentage: 25,
        rating: 4, stock: 5, brand: 'Huggies', thumbnail: 'x.png', images: const []);
    for (final width in [150.0, 158.0, 185.0]) {
      await tester.pumpWidget(wrap(SizedBox(
        width: width,
        height: width * ProductCard.gridHeight / ProductCard.gridWidth,
        child: ProductCard(product: product, fill: true, onTap: () {},
            onAdd: () => CartService.add(product)),
      )));
      await pumpFrames(tester);
      await tester.tap(find.byType(InkWell).last);
      await pumpFrames(tester);
      expect(find.text('1'), findsOneWidget);
      CartService.clear();
      await pumpFrames(tester);
    }
  });
}
