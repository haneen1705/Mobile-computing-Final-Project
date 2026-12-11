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
| Home | A (Haneen) | Starter only (real products grid, design not done yet) |
| Categories, Category products | A (Haneen) | Not started |
| Login, Sign up | B | Not started (placeholder with buttons to move on) |
| Product details | B | Placeholder (Hero image, title, price, description) |
| Cart, Profile | B | Not started |

## What the finished screens do

App flow so far: **Splash -> Onboarding (3 pages) -> Login**. Neither screen can be reached again with Back.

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
- تخطي (Skip) sits at the top start (right side in RTL) with 60px top padding, matching Figma (y = 72).
- Skip and ابدأ الآن (last page) go to Login with `pushReplacementNamed`.
- Page texts and images live in `lib/models/onboarding_item.dart`.

## Shared things you can reuse (Person B, read this)

- **Colors:** always use `AppColors` (`lib/constants/app_colors.dart`). New: `splashTop`, `splashBottom`, `onboardingTop`.
- **Font:** El Messiri is a local font (`assets/fonts/`, family `ElMessiri`) and is the theme default, so every `Text`
  uses it automatically. Prices: `AppTheme.numbers(...)` (Plus Jakarta Sans).
- **Widgets:** `ProductCard` (has the Hero; pass `useHero: false` for "similar products" on Details),
  `PriceText`, `ErrorView` (Retry button), `LoadingView`, `CircleArrowButton` (round 48px arrow button),
  `PageIndicator` (dots).
- **Cart and favorites:** `CartService.add(product)`, `CartService.items`, `CartService.total`,
  `CartService.toggleFavorite(product)`, then `setState`.
- **Data from Home to Details:** the Product comes in as the route argument:
  `final product = ModalRoute.of(context)!.settings.arguments as Product;`

### Assets exported from Figma (`assets/images/`)

| Folder | What's inside | Used by |
| --- | --- | --- |
| `Logo.png` (white), `logo-colored.png` (green) | Logos | Splash (white); Login, Sign up (green) |
| `screen-onboarding-image-*.png` | Phone mockups | Onboarding |
| `icons/` | `Mail`, `pass_outline`, `Icon-google`, `apple-logo`, `heart`, `Star`, `plus`, `Minus`, `shopping-cart`, `truck-deliver`, `search`, `mic`, `image-scan`, arrows... | Login form, Details, Cart, Home |
| `icons/Nav/` | Bottom nav icons (selected / unselected) | MainShell |
| `icons/profile/` | Profile list icons (`edit_profile`, `Order`, `Favorite`, `Address`, `settings`, `Logout`...) | Profile |
| `categories/` | 18 category photos | Categories |
| `products/`, `ads/`, `brands/`, `pattern/` | Fixed images for Home sections and header pattern | Home, headers |
| `profile_image.png` | Avatar | Profile |

Every subfolder is listed under `assets:` in `pubspec.yaml`. **If you add a new subfolder, add a line for it**,
otherwise its images won't load. File names are case-sensitive on web (`Logo.png` is not `logo.png`).

## Folders

```
lib/
  main.dart            MaterialApp: theme, Arabic RTL, named routes      (shared)
  constants/           colors, theme, route names, shared texts          (shared)
  models/              Product, Category, CartItem, OnboardingItem       (shared)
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
