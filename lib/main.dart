import 'dart:math';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'constants/app_colors.dart';
import 'constants/app_routes.dart';
import 'constants/app_theme.dart';
import 'screens/cart_screen.dart';
import 'screens/category_products_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const ZadApp());
}

/// The root of the app: theme, Arabic right-to-left layout and the named routes.
/// Shared file: tell your teammate before changing it.
class ZadApp extends StatelessWidget {
  const ZadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zad',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      // Lets you drag lists with the mouse too (Flutter web / Edge).
      scrollBehavior: const AppScrollBehavior(),

      // The design is for phones. On a wide window (laptop browser) show the
      // app in a phone-width column in the middle instead of stretching it.
      builder: (context, child) => PhoneFrame(child: child!),

      // Arabic: makes the whole app right-to-left and translates
      // built-in texts (back button tooltip, date pickers...).
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Named routes. Screens that need data read it with
      // ModalRoute.of(context)!.settings.arguments
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.onboarding: (context) => const OnboardingScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.main: (context) => const MainShell(),
        AppRoutes.details: (context) => const ProductDetailsScreen(),
        AppRoutes.categoryProducts: (context) => const CategoryProductsScreen(),
        AppRoutes.cart: (context) => const CartScreen(),
      },
    );
  }
}

/// By default Flutter on web/desktop only drags lists with touch or a trackpad,
/// not by click-and-drag with a mouse. Adding the mouse here makes every
/// ListView and PageView draggable in the browser, like on a phone.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

/// Keeps the app at most [maxWidth] wide, centered, with grey on the sides.
/// It also tells the screens (MediaQuery) that the screen is that narrow,
/// so widgets that use MediaQuery.sizeOf(context).width lay out like a phone.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  static const double maxWidth = 430;

  const PhoneFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = min(media.size.width, maxWidth);
    return ColoredBox(
      color: AppColors.surfaceGrey,
      child: Center(
        child: ClipRect(
          child: SizedBox(
            width: width,
            child: MediaQuery(
              data: media.copyWith(size: Size(width, media.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
