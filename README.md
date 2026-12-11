# Zad (زاد) - Flutter Final Project

An Arabic e-commerce (grocery) app built for the Mobile Computing course.
Design: Figma "E-commerce app - Flutter project". Data: [dummyjson.com](https://dummyjson.com/docs/products).

## Run it

```bash
flutter pub get
flutter run -d edge     # or chrome / an emulator
```

## Folders

```
lib/
  main.dart            MaterialApp: theme, Arabic RTL, named routes   (shared)
  constants/           colors, theme, route names, shared texts       (shared)
  models/              Product, Category, CartItem with fromJson      (shared)
  services/            ApiService (http), CartService (cart + favorites) (shared)
  widgets/             ProductCard, ErrorView, LoadingView, PriceText (shared)
  screens/             one file per screen; the owner is written at the top
assets/images/         images exported from Figma
```

## Who builds what

| Person A (browsing)                 | Person B (account and shopping)        |
| ----------------------------------- | -------------------------------------- |
| splash_screen.dart (AnimationController) | login_screen.dart, signup_screen.dart (Form validation) |
| onboarding_screen.dart (PageView, AnimatedContainer dots) | product_details_screen.dart (Hero, AnimatedSwitcher, favorite, counter) |
| home_screen.dart (FutureBuilder grid, offers) | cart_screen.dart (ListView, AlertDialog, total) |
| categories_screen.dart, category_products_screen.dart | profile_screen.dart (logout AlertDialog) |

Each screen file starts with a TODO list for its owner.

## Git rules

1. Work on your own branch: `feature/browsing` (A) or `feature/account` (B).
2. Only edit your own screen files. Shared files (`main.dart`, `pubspec.yaml`,
   `constants/`, `models/`, `services/`, `widgets/`) only after telling your teammate.
3. Every morning: `git pull origin main` into your branch.
4. When a screen works: push your branch, open a Pull Request into `main`, the other person merges it.
5. Check the Problems tab is empty before every push.

## Passing data between screens

```dart
// send (Home card)
Navigator.pushNamed(context, AppRoutes.details, arguments: product);

// receive (Details screen, inside build)
final product = ModalRoute.of(context)!.settings.arguments as Product;
```
