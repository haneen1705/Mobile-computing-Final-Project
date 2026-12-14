import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zad_store/main.dart';
import 'package:zad_store/constants/app_routes.dart';
import 'package:zad_store/constants/app_categories.dart';
import 'package:zad_store/services/cart_service.dart';
import 'package:zad_store/services/user_session.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zad_store/models/product.dart';
import 'package:zad_store/widgets/product_card.dart';
import 'package:zad_store/widgets/product_image.dart';
import 'package:zad_store/widgets/quantity_stepper.dart';
import 'package:zad_store/widgets/error_view.dart';
import 'package:zad_store/widgets/loading_view.dart';
import 'package:zad_store/screens/profile_screen.dart';

import 'home_overflow_test.dart' show loadElMessiri;

final bread = AppCategories.all.expand((c) => c.localProducts).first;
final fields = find.byType(TextFormField);

Future<void> tap(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pump();
  await t.tap(target);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}

Future<NavigatorState> open(
  WidgetTester t,
  String route, {
  double width = 375,
  Object? arguments,
}) async {
  await t.binding.setSurfaceSize(Size(width, 812));
  t.view.padding = FakeViewPadding(
    top: 44 * t.view.devicePixelRatio,
    bottom: 34 * t.view.devicePixelRatio,
  );
  addTearDown(t.view.resetPadding);
  await t.pumpWidget(const ZadApp());
  final nav = t.state<NavigatorState>(find.byType(Navigator));
  nav.pushReplacementNamed(route, arguments: arguments);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await t.pump();
  return nav;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await loadElMessiri();
  });
  tearDown(() {
    CartService.clear();
    for (final p in CartService.favoriteProducts.values.toList()) {
      CartService.toggleFavorite(p);
    }
    UserSession.signOut();
    UserSession.rememberedEmail = '';
  });

  testWidgets('Login rejects invalid credentials and remembers only email', (
    t,
  ) async {
    final nav = await open(t, AppRoutes.login, width: 360);
    await t.enterText(fields.first, 'invalid');
    await t.enterText(fields.last, '123');
    await tap(t, find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    expect(find.text('البريد الإلكتروني غير صحيح'), findsOneWidget);
    expect(find.text('كلمة المرور يجب ألا تقل عن 6 أحرف'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await t.enterText(fields.first, 'name@example.com');
    await t.enterText(fields.last, 'secret');
    await tap(t, find.byType(Checkbox));
    await tap(t, find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    expect(UserSession.rememberedEmail, 'name@example.com');
    expect(UserSession.current.value.isGuest, isFalse);
    expect(nav.canPop(), isFalse);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Sign up scrolls with validation errors and clears the auth stack',
    (t) async {
      final nav = await open(t, AppRoutes.login);
      await tap(t, find.text('إنشاء حساب جديد'));
      expect(fields, findsNWidgets(4));
      await tap(t, find.text('التسجيل'));
      expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
      for (final entry in [
        'نور',
        'علي',
        'n@example.com',
        'secret',
      ].asMap().entries) {
        await t.enterText(fields.at(entry.key), entry.value);
      }
      await tap(t, find.text('التسجيل'));
      expect(UserSession.current.value.name, 'نور علي');
      expect(nav.canPop(), isFalse);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Guest access, profile editing, favorites and logout confirmation',
    (t) async {
      final nav = await open(t, AppRoutes.login, width: 430);
      await tap(t, find.text('الدخول كضيف'));
      await tap(t, find.text('حسابك').last);
      expect(find.text('تصفح كضيف'), findsOneWidget);
      UserSession.signIn('me@example.com');
      await t.pump();
      await tap(
        t,
        find
            .descendant(
              of: find.byType(ProfileScreen),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await t.enterText(fields.first, 'ريم');
      await t.enterText(fields.last, '0123456789');
      await tap(t, find.text('حفظ'));
      expect(find.text('ريم'), findsOneWidget);
      expect(find.text('0123456789'), findsOneWidget);
      CartService.toggleFavorite(bread);
      await tap(t, find.text('المفضلة'));
      expect(find.text(bread.title), findsOneWidget);
      await tap(t, find.byIcon(Icons.favorite));
      expect(CartService.isFavorite(bread), isFalse);
      nav.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('إلغاء'));
      expect(UserSession.current.value.isGuest, isFalse);
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.widgetWithText(TextButton, 'تسجيل الخروج'));
      expect(UserSession.current.value.isGuest, isTrue);
      expect(fields, findsNWidgets(2));
      expect(nav.canPop(), isFalse);
    },
  );

  testWidgets(
    'Bakery Hero, thumbnail transition, favorite, quantity and cart route',
    (t) async {
      final bakery = AppCategories.all.firstWhere(
        (c) => c.localProducts.contains(bread),
      );
      await open(t, AppRoutes.categoryProducts, arguments: bakery, width: 360);
      await t.pumpAndSettle();
      expect(
        t.widget<ProductCard>(find.byType(ProductCard).first).useHero,
        isTrue,
      );
      await t.tap(find.byType(ProductCard).first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 120));
      await t.pumpAndSettle();
      final hero = find.byWidgetPredicate(
        (w) => w is Hero && w.tag == bread.heroTag,
      );
      expect(hero, findsOneWidget);
      final switcher = find.descendant(
        of: hero,
        matching: find.byType(AnimatedSwitcher),
      );
      const path = 'assets/images/products/bread_2.png';
      await t.tap(
        find.byWidgetPredicate((w) => w is ProductImage && w.path == path),
      );
      await t.pump();
      final images = find.descendant(
        of: switcher,
        matching: find.byType(ProductImage),
      );
      expect(images, findsNWidgets(2));
      await t.pumpAndSettle();
      expect(t.widget<ProductImage>(images).path, path);
      await tap(t, find.byTooltip('المفضلة'));
      expect(CartService.isFavorite(bread), isTrue);
      final plus = find
          .descendant(
            of: find.byType(QuantityStepper).first,
            matching: find.byType(InkWell),
          )
          .last;
      await tap(t, plus);
      await tap(t, plus);
      await tap(t, find.text('أضف إلى السلة'));
      expect(CartService.quantityOf(bread), 2);
      await tap(t, find.text('اذهب إلى السلة'));
      expect(find.text('سلة التسوق'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Cart totals, delivery time, cancellation, removal and demo checkout',
    (t) async {
      CartService.add(bread, quantity: 2);
      await open(t, AppRoutes.cart, width: 360);
      expect(find.text('30.00 ر.س'), findsNWidgets(2));
      await tap(t, find.text('توصيل مجدول'));
      await tap(t, find.text('16:00 - 16:30'));
      expect(find.textContaining('16:00 - 16:30'), findsOneWidget);
      await tap(t, find.byIcon(Icons.remove).first);
      expect(CartService.total, 15);
      await tap(t, find.byIcon(Icons.remove).first);
      await tap(t, find.text('إلغاء'));
      expect(CartService.count, 1);
      await t.longPress(find.text(bread.title).first);
      await t.pumpAndSettle();
      await tap(t, find.text('حذف'));
      expect(find.text('السلة فارغة'), findsOneWidget);
      CartService.add(bread);
      await t.pumpAndSettle();
      await tap(t, find.text('متابعة للدفع'));
      await tap(t, find.text('تأكيد تجريبي'));
      expect(CartService.count, 0);
    },
  );

  testWidgets('Compact phone supports validation and a keyboard inset', (
    t,
  ) async {
    await open(t, AppRoutes.login, width: 320);
    await t.binding.setSurfaceSize(const Size(320, 640));
    t.view.viewInsets = FakeViewPadding(bottom: 230 * t.view.devicePixelRatio);
    addTearDown(t.view.resetViewInsets);
    await t.pump();
    await tap(t, find.text('إنشاء حساب جديد'));
    await tap(t, find.text('التسجيل'));
    expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
  });
  for (final route in [AppRoutes.cart, AppRoutes.details]) {
    testWidgets(
      '$route loads groceries, retries a failure and renders the result',
      (t) async {
        final response = Completer<http.Response>();
        int calls = 0;
        final product = Product.fromJson({
          'id': 1,
          'category': 'groceries',
          'title': 'Test',
          'price': 18009.99,
          'stock': 5,
          'thumbnail': bread.thumbnail,
        });
        CartService.add(product);
        await http.runWithClient(
          () async {
            await open(t, route, width: 360, arguments: product);
            await t.drag(find.byType(ListView).first, const Offset(0, -900));
            await t.pump();
            expect(find.byType(LoadingView), findsOneWidget);
            response.complete(http.Response('', 503));
            await t.pumpAndSettle();
            expect(find.byType(ErrorView), findsOneWidget);
            await tap(t, find.byIcon(Icons.refresh));
            await t.pumpAndSettle();
            expect(calls, 2);
            expect(find.byType(ErrorView), findsNothing);
            expect(find.byType(ProductCard), findsWidgets);
            if (route == AppRoutes.details) {
              expect(find.text('Apple'), findsOneWidget);
            }
          },
          () => MockClient((request) async {
            expect(request.url.path, '/products/category/groceries');
            if (++calls == 1) return response.future;
            return http.Response(
              '{"products":[{"id":9,"price":4,"stock":8,"title":"Apple","thumbnail":"${bread.thumbnail}"}]}',
              200,
            );
          }),
        );
      },
    );
  }
}
