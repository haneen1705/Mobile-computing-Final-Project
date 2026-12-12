# Zad (زاد) - Flutter Final Project

An Arabic (right-to-left) grocery e-commerce app for the Mobile Computing course.
Design: Figma "E-commerce app - Flutter project". Product data: [dummyjson.com](https://dummyjson.com/docs/products).

## Run it

```bash
flutter pub get
flutter run -d edge     # or chrome / an emulator
```

After `pub get` on Windows, 3 generated files under `windows/flutter/` show as changed.
Don't commit them: `git checkout -- windows/flutter`.

## Progress

| Screen | Owner | Status |
| --- | --- | --- |
| Splash | A (Haneen) | Done |
| Onboarding (3 pages) | A (Haneen) | Done |
| Home | A (Haneen) | Done |
| Categories | A (Haneen) | Done |
| Category products | A (Haneen) | Done |
| Login, Sign up | B | Not started (placeholder with buttons to move on) |
| Product details | B | Placeholder (Hero image, title, price, description) |
| Cart | B | Not started (opened from the green cart button) |
| Profile | B | Not started (3rd tab) |

## What the finished screens do

App flow: **Splash -> Onboarding (3 pages) -> Login -> MainShell** (bottom nav: الرئيسية, الفئات, حسابك +
a floating green cart button). Splash and Onboarding can't be reached again with Back.

### Splash (`lib/screens/splash_screen.dart`)
Covers the bonus **AnimationController** requirement.
- One `AnimationController` runs for 2 seconds; three animations read from it in their own time slots (`Interval`):
  the green gradient circle grows from the center (0 - 0.5), the logo shrinks from 1.8x to normal (0.4 - 1)
  and fades in (0.4 - 0.8). This recreates Figma "Splash Screen 2" -> "Splash Screen 1".
- `AnimatedBuilder` redraws each frame; when the animation ends it goes to onboarding with `pushReplacementNamed`
  (so Back doesn't return to the splash).

### Onboarding (`lib/screens/onboarding_screen.dart`)
- A `Stack`: green glow at the top, a `PageView` of the 3 phone images, a white sheet with a curved top
  (`ClipPath` + `_CurvedTopClipper`) and the تخطي (Skip) button.
- `_currentPage` is the state; `onPageChanged` calls `setState`.
- Three **implicit animations**: `AnimatedSwitcher` (text fades between pages), `AnimatedContainer`
  (active dot grows, in `widgets/page_indicator.dart`) and `AnimatedOpacity` (back button hidden on page 1).
- Skip and ابدأ الآن (last page) go to Login with `pushReplacementNamed`.
- Page texts and images live in `lib/models/onboarding_item.dart`.

### MainShell (`lib/screens/main_shell.dart`)
- `BottomNavigationBar` with 3 tabs (Home, Categories, Profile) inside an `IndexedStack`, so each tab keeps its
  scroll position. A green line under the selected tab slides with `AnimatedAlign`.
- **Cart is not a tab anymore**: the round green `FloatingActionButton` opens it with `pushNamed(AppRoutes.cart)`.

### Home (`lib/screens/home_screen.dart`, parts in `lib/widgets/home/`)
- **Transparent `AppBar`** with the greeting and the delivery address (`home_greeting.dart`). It turns green when
  the page scrolls under it (`WidgetStateColor` + `scrolledUnder`).
  Tapping the address opens a **`BottomSheet`** with 3 addresses; the chosen one comes back with `Navigator.pop`.
- **Header** (`home_header.dart`): a `Stack` with the big green circle, the search field, "تبغي أساعدك؟" and 4 quick actions.
  Pressing Search on the keyboard swaps the products list for `ApiService.searchProducts(text)`.
- **عروض اليوم** (`today_offers_section.dart`): a countdown made with `Timer` + `setState`, and a horizontal list of
  4 fixed offers (`models/home_offer.dart`). Each has a + button that becomes a counter.
- **Ads** (`ads_carousel.dart`): a `PageView` that auto-plays, with `AnimatedContainer` dots.
- **Brands** (`brands_row.dart`): a marquee that scrolls by itself (`AnimationController` + `Transform.translate`).
- **منتجات تناسب ذوقك**: a `FutureBuilder` over `ApiService.getProducts()`, showing `LoadingView`, then `ErrorView` with
  Retry, then a horizontal `ListView` of `ProductCard`. The green wave behind it is a `ClipPath` (`wave_background.dart`).
  Tapping a card opens Details with the Product as the route argument (**Hero** animation on the image).
  Adding to the cart shows a **`SnackBar`**.

### Categories (`lib/screens/categories_screen.dart`)
- A search field and a **`GridView`** with 3 cards per row (`widgets/categories/category_card.dart`, a real `Card`).
- The 18 categories are a local list with our Figma names, pictures and colors: `lib/constants/app_categories.dart`.
  الاحتياجات اليومية was replaced by **عناية وتجميل** (skincare + makeup).
- Typing filters the cards (`setState` on every letter).
- Tapping a card: `Navigator.pushNamed(context, AppRoutes.categoryProducts, arguments: category)` (passing data).

### Category products (`lib/screens/category_products_screen.dart`)
- `AppBar` with the category name and a round back button on the right.
- A search field that filters the loaded products while typing.
- A **`TabBar`** (الكل, العروض = 10% off or more, الأعلى تقييماً = rating 4+) with a `TabBarView`, so you can also swipe.
- The filter button opens a **`BottomSheet`** to sort by price (low/high) or rating.
- A `FutureBuilder` over `ApiService.getProductsForCategory(category)`: `LoadingView`, `ErrorView` + Retry,
  then a 2-column `GridView` of `ProductCard(fill: true)`.

**Where the products come from:** dummyjson has no Arabic grocery categories, and almost all its food is in one
`groceries` category. So each card says which dummyjson categories to load (`apiSlugs`) and, for food, which product
ids to keep (`productIds`); e.g. منتجات الألبان keeps Milk (32) and Eggs (23). dummyjson has no bread, so المخبوزات
shows 4 fixed breads from the Figma frame (`localProducts`, ids 2001+, pictures in `assets/images/products/`).
الأسماك and اللحوم have only 1 product each because dummyjson only has one.

## Requirements checklist (from the project PDF)

| Requirement | Where | Status |
| --- | --- | --- |
| 4+ screens (Splash, Home, Details, ...) | all screens | Done (Details is still a placeholder) |
| Scaffold + AppBar, Row, Column, Stack, Container, Padding, Card | Home, Categories | Done |
| ListView / GridView | Home (ListView), Categories + Category products (GridView) | Done |
| StatefulWidget + setState, a button that changes the screen | + button / counter, search, tabs | Done |
| **Form + TextFormField + validation** | Login, Sign up (B) | **Left** |
| Named routes + passing data | `AppRoutes`, Product / Category as route arguments | Done |
| BottomNavigationBar / TabBar / Drawer | MainShell, Category products | Done |
| AlertDialog / SnackBar / BottomSheet | SnackBar + BottomSheet done | AlertDialog **left** (Cart delete or Logout, B) |
| http API + model with fromJson | `ApiService`, `Product.fromJson` | Done |
| FutureBuilder + loading + error with Retry | Home, Category products | Done |
| 2+ implicit animations + Hero | Onboarding, ProductCard, MainShell; Hero card -> Details | Done |
| Bonus: AnimationController | Splash, Brands marquee | Done |
| Folders: screens, models, widgets, services | `lib/` | Done |

## What's left

**Person B**
- **Login / Sign up:** `Form` with `GlobalKey<FormState>`, `TextFormField`s with validators (email, password...),
  `SnackBar` when invalid, `pushReplacementNamed(AppRoutes.main)` on success. *This is the only requirement nobody has done yet.*
- **Product details:** thumbnails, heart, rating, quantity (reuse `QuantityStepper`), أضف إلى السلة -> `CartService.add`,
  similar products with `ProductCard(useHero: false)`. Use `ProductImage(path: product.thumbnail)` for the picture,
  because some products have asset pictures (offers, breads).
- **Cart:** list of `CartService.items` with `QuantityStepper`, total, an **`AlertDialog`** before deleting an item, empty state.
- **Profile:** avatar, settings cards, Logout with an **`AlertDialog`**, then
  `pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false)`.

**Person A**
- Commit Home + Categories on `feature/browsing`, push, and open a Pull Request into `main`.

## Shared things you can reuse (Person B, read this)

- **Colors:** always use `AppColors` (`lib/constants/app_colors.dart`). New: `yellowSolid` (counter +).
- **Font:** El Messiri is a local font (`assets/fonts/`, family `ElMessiri`) and is the theme default, so every `Text`
  uses it automatically. Prices: `AppTheme.numbers(...)` (Plus Jakarta Sans).
- **Widgets:**
  - `ProductCard`: the Figma product card (a `Card`, 154 x 236). Heart, discount badge, and a + button that turns into
    a - 1 + counter once the product is in the cart. Pass `useHero: false` for "similar products" on Details, and
    `fill: true` inside a `GridView` (green image box style).
  - `QuantityStepper`: the round - 2 + counter. Use it in Cart and Details.
  - `ProductImage(path: ...)`: shows a network or an asset picture (paths starting with `assets/`).
  - `SearchField`, `PriceText`, `ErrorView` (Retry button), `LoadingView`, `CircleArrowButton`, `PageIndicator`.
- **Cart and favorites (`CartService`) changed:** `add`, `increase`, `decrease` (removes at 1), `remove`, `clear`,
  `quantityOf(product)`, `items`, `count`, `total`, `isFavorite`, `toggleFavorite`.
  **Always change the cart through these methods**: they notify `CartService.changes` (a `ValueNotifier`), and
  every card listens to it, so a counter on Home updates when you change the quantity in Cart.
  To refresh your own screen: `CartService.changes.addListener(...)` in `initState` (remove it in `dispose`) and `setState`.
- **Data from a card to Details:** the Product comes in as the route argument:
  `final product = ModalRoute.of(context)!.settings.arguments as Product;`
- **Models:** `Product` now has a `const` constructor (for fixed products). `Category` now has `name`, `image`, `color`,
  `apiSlugs`, `productIds`, `localProducts`.
- **`main.dart`:** `AppScrollBehavior` (lets the mouse drag lists on web) and `PhoneFrame` (on a wide window the app
  stays phone-width, max 430px, centered).
- **Tests:** `flutter test test/home_overflow_test.dart` checks Home, the cards and Categories for overflow at 360-430px.
- **After a change to a model or to assets, do a full restart** (Stop, then Run). Hot reload keeps old objects and can
  show a red "Null is not a subtype of String" screen.

### Assets exported from Figma (`assets/images/`)

| Folder | What's inside | Used by |
| --- | --- | --- |
| `Logo.png` (white), `logo-colored.png` (green) | Logos | Splash (white); Login, Sign up (green) |
| `screen-onboarding-image-*.png` | Phone mockups | Onboarding |
| `icons/` | `Mail`, `pass_outline`, `Icon-google`, `apple-logo`, `heart`, `Star`, `plus`, `Minus`, `shopping-cart`, `truck-deliver`, `search`, `mic`, `image-scan`, arrows... | Login form, Details, Cart, Home |
| `icons/Nav/` | Bottom nav icons (selected / unselected) | MainShell |
| `icons/profile/` | Profile list icons (`edit_profile`, `Order`, `Favorite`, `Address`, `settings`, `Logout`...) | Profile |
| `categories/` | 18 category pictures (`beauty.png`: Unsplash photo by pmv chamara) | Categories |
| `products/`, `ads/`, `brands/`, `pattern/` | Fixed images for Home sections and header pattern | Home, headers |
| `profile_image.png` | Avatar | Profile |

Every subfolder is listed under `assets:` in `pubspec.yaml`. **If you add a new subfolder, add a line for it**,
otherwise its images won't load. File names are case-sensitive on web (`Logo.png` is not `logo.png`).

## Folders

```
lib/
  main.dart            MaterialApp: theme, Arabic RTL, named routes      (shared)
  constants/           colors, theme, route names, texts, category list   (shared)
  models/              Product, Category, CartItem, OnboardingItem, HomeOffer (shared)
  services/            ApiService (http), CartService (cart + favorites) (shared)
  widgets/             reusable widgets                                  (shared)
  screens/             one file per screen; the owner is written at the top
assets/images/         images exported from Figma
assets/fonts/          El Messiri font files
```

## Git rules

1. Work on your own branch: `feature/browsing` (A) or `feature/account` (B).
2. Only edit your own screen files. Shared files (`main.dart`, `pubspec.yaml`, `constants/`, `models/`,
   `services/`, `widgets/`) only after telling your teammate.
3. Before you start each day: `git checkout main`, `git pull`, then `git checkout <your branch>` and `git merge main`.
4. When a screen works: push your branch, open a Pull Request into `main`, the other person reviews and merges it.
5. Check the Problems tab is empty before every push.
