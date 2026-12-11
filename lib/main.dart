import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
