# Zad — Arabic Grocery Shopping App

Zad (زاد) is a right-to-left grocery shopping application developed with Flutter as a Mobile Computing course project. It follows the supplied Figma design and demonstrates product discovery, category browsing, product details, cart interactions, and local account flows.

- **Design reference:** [Zad — E-commerce App (Figma)](https://www.figma.com/design/KnD14xftPEUP59BYiosr31/E-commerce-app---Flutter-project--Copy-?node-id=0-1)
- **Product data:** [DummyJSON Products API](https://dummyjson.com/docs/products)
- **Flutter package:** `zad_store`

## Contents

- [Project Overview](#project-overview)
- [Application Flow](#application-flow)
- [Features and Screens](#features-and-screens)
- [Technical Architecture](#technical-architecture)
- [API and Data Models](#api-and-data-models)
- [State Management](#state-management)
- [Design System and Assets](#design-system-and-assets)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Testing and Build](#testing-and-build)
- [Course Requirements Coverage](#course-requirements-coverage)
- [Team Contributions](#team-contributions)
- [Scope and Limitations](#scope-and-limitations)

## Project Overview

Zad provides an Arabic grocery-shopping experience. Users can browse products and categories, view product information, manage a local shopping cart, and access a profile area.

The project demonstrates:

- Flutter UI development and responsive layouts.
- Right-to-left (RTL) application layout and Arabic localization.
- Named-route navigation and passing data between screens.
- REST API integration and JSON model parsing.
- Local state management for cart, favorites, and user sessions.
- Reusable widgets and separation of application responsibilities.
- Implicit and explicit animations, including a Hero transition.

The remote product catalog is supplied by DummyJSON. Grocery-specific content that is not adequately represented by the remote catalog is configured locally.

## Application Flow

```mermaid
flowchart TD
    A[Splash] --> B[Onboarding]
    B --> C[Login]
    C --> D[Main Application]
    C --> E[Sign Up]
    E --> D
    F[Continue as Guest] --> D
    D --> G[Home]
    D --> H[Categories]
    D --> I[Profile]
    D --> J[Cart]
    G --> K[Product Details]
    H --> L[Category Products]
    L --> K
    K --> J
```

Named routes are centralized in `lib/constants/app_routes.dart`. Product and category data are passed to destination screens through route arguments. The main navigation shell preserves the state of its primary tabs; the cart is also accessible through the cart shortcut in the application UI.

## Features and Screens

### Splash and Onboarding

- Displays the Zad brand identity.
- Uses an `AnimationController` for the splash transition.
- Presents three onboarding pages through `PageView`.
- Supports swipe navigation, page indicators, Skip, and Start actions.

### Login

- Provides email and password fields with form validation.
- Supports password visibility and a Remember Me option.
- Provides guest access and navigation to Sign Up.
- Displays validation feedback for invalid input.
- Keeps the account flow local; it does not authenticate against a remote identity provider.

### Sign Up

- Collects first name, last name, email, and password.
- Validates the submitted fields.
- Provides navigation back to Login.
- Continues to the main application after successful demo registration.

### Home

- Displays the greeting and delivery-address area.
- Provides product search and quick actions.
- Includes Today's Offers and add-to-cart interactions.
- Displays the advertisement carousel and brands row.
- Loads recommended products from the API.
- Shows loading, error/retry, and empty-result states where applicable.

### Categories

- Displays the locally configured grocery categories in a searchable grid.
- Opens the corresponding Category Products screen when a category is selected.

### Category Products

- Loads products according to the selected category configuration.
- Supports product search and product filtering.
- Provides tabs for all products, offers, and top-rated products.
- Supports sorting by price and rating.
- Displays products in a two-column grid.
- Uses local product data for categories that are not adequately represented by the remote catalog.

### Product Details

- Receives a `Product` object through route arguments.
- Displays product images, rating, availability, price, discount, brand, and description when the data is available.
- Supports image selection with an `AnimatedSwitcher` transition.
- Uses a `Hero` transition between a product card and its details image.
- Supports favorites and quantity selection.
- Adds the selected quantity to the shared cart and displays feedback.
- Loads similar products with loading and error/retry states.

### Cart

- Displays cart items, quantities, and calculated totals.
- Supports increasing and decreasing quantities.
- Confirms item removal through an `AlertDialog`.
- Provides a delivery-slot selection interface for demonstration.
- Displays suggested products and an empty-cart state.
- Includes a demo checkout confirmation; it does not process a payment or submit a real order.

### Profile

- Displays the current local user or guest information.
- Supports editing profile details in the current in-memory session.
- Provides access to the shared favorites list.
- Confirms logout before returning to Login.
- Shows informational feedback for options that are not connected to backend services.

## Technical Architecture

The application is organized by responsibility:

- **Screens** contain page-level layouts, navigation, and screen interactions.
- **Widgets** contain reusable interface components.
- **Models** represent application and API data, including JSON deserialization.
- **Services** centralize API access and shared application state.
- **Constants** contain route names, colors, theme configuration, strings, and category definitions.

The root widget, `ZadApp`, configures the theme, Arabic locale, localization delegates, named routes, scroll behavior, and the responsive phone-width frame.

### Navigation and layout

- `AppRoutes` centralizes named route definitions.
- `MainShell` hosts the main navigation areas and preserves tab state.
- `AppScrollBehavior` enables mouse dragging for scrollable content on web and desktop.
- `PhoneFrame` constrains the application to a maximum width of 430 logical pixels on wider windows.

### Reusable UI components

Reusable components include `ProductCard`, `ProductImage`, `QuantityStepper`, `PriceText`, `SearchField`, `LoadingView`, `ErrorView`, `PageIndicator`, and `CircleArrowButton`.

## API and Data Models

API requests are centralized in `lib/services/api_service.dart` and use the DummyJSON base URL:

```text
https://dummyjson.com
```

The application uses the following product endpoints:

| Purpose | Endpoint |
|---|---|
| Home product list | `GET /products?limit=30` |
| Products by category | `GET /products/category/{slug}` |
| Product search | `GET /products/search?q={query}` |
| Product details data | `GET /products/{id}` |
| API category list | `GET /products/categories` |

### Data models

**Product** (`lib/models/product.dart`) represents product information, including ID, title, description, category, price, discount percentage, rating, stock availability, brand, thumbnail, and image gallery. `Product.fromJson` converts API JSON into a typed product object.

**Category** (`lib/models/category.dart`) represents category display information and product-source configuration. The displayed category list is configured in `lib/constants/app_categories.dart`; a category can define API slugs, product IDs to retain, or local products.

### Loading and error handling

API-backed screens represent the request lifecycle through loading, success, error/retry, and applicable empty-result states. Shared `LoadingView` and `ErrorView` widgets are used to keep feedback consistent.

DummyJSON supplies sample product data. It is not a live grocery inventory and does not provide real-time stock or pricing.

## State Management

The application uses Flutter's built-in state mechanisms rather than an external state-management package.

### Cart and favorites

`CartService` (`lib/services/cart_service.dart`) maintains shared cart and favorites state. It supports adding products, changing quantities, removing items, clearing the cart, calculating cart totals and counts, and toggling/checking favorites. Its `ValueNotifier` notifies listening widgets when shared cart or favorites data changes.

### User session

`UserSession` (`lib/services/user_session.dart`) maintains the current demo user through a `ValueNotifier`. It supports login-form flow, demo registration, guest access, profile updates, and logout. Session data is held in memory for the current application run and is not backed by a user database.

## Design System and Assets

- The interface uses Arabic text and right-to-left layout.
- Shared colors are defined in `AppColors`.
- Shared typography and component styling are configured in `AppTheme`.
- El Messiri is bundled locally for Arabic text.
- Plus Jakarta Sans is used for numeric price styling.
- Images and icons are stored under `assets/images/`.
- Font files are stored under `assets/fonts/`.

Flutter asset paths are case-sensitive on web. New asset subfolders must be declared in the `assets` section of `pubspec.yaml`.

## Project Structure

```text
lib/
├── main.dart
├── constants/
│   ├── app_categories.dart
│   ├── app_colors.dart
│   ├── app_routes.dart
│   ├── app_strings.dart
│   └── app_theme.dart
├── models/
│   ├── cart_item.dart
│   ├── category.dart
│   ├── home_offer.dart
│   ├── onboarding_item.dart
│   └── product.dart
├── screens/
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── main_shell.dart
│   ├── home_screen.dart
│   ├── categories_screen.dart
│   ├── category_products_screen.dart
│   ├── product_details_screen.dart
│   ├── cart_screen.dart
│   └── profile_screen.dart
├── services/
│   ├── api_service.dart
│   ├── cart_service.dart
│   └── user_session.dart
└── widgets/
    ├── categories/
    └── home/

assets/
├── fonts/
└── images/

test/
├── account_test.dart
└── home_overflow_test.dart
```

## Getting Started

### Prerequisites

- Flutter SDK and a Dart SDK compatible with the constraint in `pubspec.yaml`.
- Google Chrome, an Android emulator, or a connected device.
- Internet access for API-backed product content.

### Install dependencies

Run from the repository root:

```bash
flutter pub get
```

### Run on Chrome

```bash
flutter run -d chrome
```

### Run on an Android emulator or connected device

List available devices:

```bash
flutter devices
```

Then run the application using the device ID shown by Flutter:

```bash
flutter run -d <device-id>
```

### Build an Android release APK

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Testing and Build

Run the following checks from the repository root:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The test suite includes coverage for account forms and navigation, guest access, profile editing, favorites, logout, product details interactions, cart calculations and interactions, and layout behavior.

**Latest reported local verification:** `flutter analyze` completed with no issues, `flutter test` passed all 15 tests, Chrome launch succeeded, and `flutter build apk --release` generated the Android release APK. Re-run these checks after any subsequent code changes.

## Course Requirements Coverage

The implementation demonstrates the following course concepts:

- [x] Multiple application screens, including Splash, Home, Product Details, and supporting screens.
- [x] `Scaffold`, `AppBar`, `Row`, `Column`, `Stack`, `Container`, `Padding`, and `Card` layouts.
- [x] `ListView` and `GridView` for scrollable product and category content.
- [x] Stateful interaction using `StatefulWidget` and `setState`.
- [x] Forms using `TextFormField` and validation.
- [x] Named routes and data passed between screens.
- [x] Navigation using the application's bottom navigation and category tabs.
- [x] `AlertDialog` and `SnackBar` interactions.
- [x] HTTP requests using the `http` package.
- [x] Model classes with `fromJson` parsing.
- [x] `FutureBuilder` with loading, error, and retry states for API-backed content.
- [x] Implicit animations and an explicit animation using `AnimationController`.
- [x] A `Hero` transition between a product card and Product Details.
- [x] Separation of code into screens, models, widgets, and services.

## Team Contributions

### Haneen Al-Metwally

- Splash screen and onboarding flow.
- Home screen and product-browsing sections.
- Categories and Category Products screens.

### Tasneem Shaaban

- Login and Sign Up screens.
- Product Details screen.
- Cart screen and shopping interactions.
- Profile screen and local user-session interactions.

### Shared project foundation

The project is built on a shared foundation, including application setup, navigation integration, design system, data models, API integration, shared services, and reusable widgets. Shared-file changes were coordinated to maintain compatibility between the two feature areas.

## Scope and Limitations

Zad is a course demonstration application. The following capabilities are local or illustrative rather than production backend integrations:

- Login and registration do not authenticate against a remote account service.
- User-session data is held in memory and is not persisted after the application closes.
- Cart and favorites are maintained locally in memory.
- Google and Apple sign-in are not connected to provider authentication.
- Password recovery is informational/demo-only.
- Checkout is a demonstration flow; no payment is processed and no real order is submitted.
- Delivery scheduling, address management, order history, AI features, subscriptions, and settings are not connected to backend services.
- DummyJSON supplies sample product data rather than live grocery inventory.

A production release would require backend authentication, persistent storage, live inventory and order services, and a payment integration. These services are outside the scope of the current course implementation.
